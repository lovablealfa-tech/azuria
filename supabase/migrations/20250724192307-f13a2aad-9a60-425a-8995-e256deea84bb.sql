-- Criar conta de administrador
INSERT INTO auth.users (id, email, encrypted_password, email_confirmed_at, created_at, updated_at, raw_app_meta_data, raw_user_meta_data)
VALUES (
  gen_random_uuid(),
  'zromulo.barbosa@icloud.com',
  crypt('admin123', gen_salt('bf')),
  now(),
  now(),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{"name":"Rômulo Barbosa"}'
);

-- Criar perfil correspondente na tabela user_profiles
INSERT INTO public.user_profiles (id, email, name, is_pro, created_at, updated_at)
VALUES (
  (SELECT id FROM auth.users WHERE email = 'zromulo.barbosa@icloud.com'),
  'zromulo.barbosa@icloud.com',
  'Rômulo Barbosa',
  true, -- Admin tem acesso premium automaticamente
  now(),
  now()
);