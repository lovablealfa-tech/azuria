-- Atualizar senha do usuário administrador para uma senha forte
-- Primeiro obtemos o ID do usuário
UPDATE auth.users 
SET encrypted_password = crypt('Admin123!@#', gen_salt('bf'))
WHERE email = 'zromulo.barbosa@icloud.com';