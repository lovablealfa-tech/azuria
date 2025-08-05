
-- Criação da tabela de perfis de usuário
CREATE TABLE IF NOT EXISTS user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT,
  email TEXT,
  avatar_url TEXT,
  is_pro BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Adicionar política RLS para acesso aos dados
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Políticas para usuários autenticados lerem seu próprio perfil
CREATE POLICY "Usuários podem ler seu próprio perfil"
  ON user_profiles FOR SELECT
  USING (auth.uid() = id);
  
-- Políticas para usuários autenticados atualizarem seu próprio perfil
CREATE POLICY "Usuários podem atualizar seu próprio perfil"
  ON user_profiles FOR UPDATE
  USING (auth.uid() = id);
  
-- Trigger para atualizar o campo updated_at
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_profile_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW
  EXECUTE PROCEDURE update_modified_column();
  
-- Política para permitir a inserção de perfil ao criar conta
CREATE POLICY "Usuários podem criar seu próprio perfil"
  ON user_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);
