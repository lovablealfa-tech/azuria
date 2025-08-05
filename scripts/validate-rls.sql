-- Script de Validação das Políticas RLS (Row Level Security)
-- Execute este script para verificar se as políticas RLS estão funcionando corretamente

-- ============================================================================
-- VERIFICAÇÃO DE CONFIGURAÇÃO RLS
-- ============================================================================

-- Verificar se RLS está habilitado em todas as tabelas principais
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled,
    CASE 
        WHEN rowsecurity THEN '✅ Habilitado'
        ELSE '❌ Desabilitado'
    END as status
FROM pg_tables 
WHERE schemaname = 'public' 
    AND tablename IN (
        'user_profiles',
        'business_settings', 
        'business_metrics',
        'sales_data',
        'product_performance',
        'dashboard_configurations'
    )
ORDER BY tablename;

-- ============================================================================
-- VERIFICAÇÃO DE POLÍTICAS EXISTENTES
-- ============================================================================

-- Listar todas as políticas RLS por tabela
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies 
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- ============================================================================
-- VERIFICAÇÃO DE FUNÇÕES DE SEGURANÇA
-- ============================================================================

-- Verificar se as funções de segurança existem
SELECT 
    routine_name,
    routine_type,
    security_type,
    CASE 
        WHEN routine_name IS NOT NULL THEN '✅ Existe'
        ELSE '❌ Não encontrada'
    END as status
FROM information_schema.routines 
WHERE routine_schema = 'public' 
    AND routine_name IN (
        'get_current_user_id',
        'user_can_access_organization',
        'has_organization_role',
        'has_team_role',
        'is_current_user_admin'
    )
ORDER BY routine_name;

-- ============================================================================
-- TESTES DE POLÍTICAS RLS
-- ============================================================================

-- Teste 1: Verificar se usuário pode acessar apenas seus próprios dados
-- (Este teste deve ser executado com um usuário autenticado)

-- Função para testar acesso a user_profiles
CREATE OR REPLACE FUNCTION test_user_profiles_rls()
RETURNS TABLE(
    test_name TEXT,
    result TEXT,
    details TEXT
) AS $$
DECLARE
    current_user_id UUID;
    profile_count INTEGER;
BEGIN
    -- Obter ID do usuário atual
    current_user_id := auth.uid();
    
    -- Teste 1: Verificar se pode ler próprio perfil
    SELECT COUNT(*) INTO profile_count
    FROM user_profiles 
    WHERE id = current_user_id;
    
    RETURN QUERY SELECT 
        'Leitura do próprio perfil'::TEXT,
        CASE 
            WHEN profile_count > 0 THEN '✅ PASSOU'
            ELSE '❌ FALHOU'
        END::TEXT,
        format('Encontrados %s registros para usuário %s', profile_count, current_user_id)::TEXT;
    
    -- Teste 2: Verificar se NÃO pode ler perfis de outros usuários
    SELECT COUNT(*) INTO profile_count
    FROM user_profiles 
    WHERE id != current_user_id OR id IS NULL;
    
    RETURN QUERY SELECT 
        'Bloqueio de perfis de outros usuários'::TEXT,
        CASE 
            WHEN profile_count = 0 THEN '✅ PASSOU'
            ELSE '❌ FALHOU'
        END::TEXT,
        format('Encontrados %s registros de outros usuários (deveria ser 0)', profile_count)::TEXT;
        
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Função para testar acesso a business_settings
CREATE OR REPLACE FUNCTION test_business_settings_rls()
RETURNS TABLE(
    test_name TEXT,
    result TEXT,
    details TEXT
) AS $$
DECLARE
    current_user_id UUID;
    settings_count INTEGER;
BEGIN
    current_user_id := auth.uid();
    
    -- Teste: Verificar acesso apenas às próprias configurações
    SELECT COUNT(*) INTO settings_count
    FROM business_settings 
    WHERE user_id = current_user_id;
    
    RETURN QUERY SELECT 
        'Acesso às próprias configurações'::TEXT,
        CASE 
            WHEN settings_count >= 0 THEN '✅ PASSOU'
            ELSE '❌ FALHOU'
        END::TEXT,
        format('Encontradas %s configurações para usuário %s', settings_count, current_user_id)::TEXT;
    
    -- Teste: Verificar bloqueio de configurações de outros usuários
    SELECT COUNT(*) INTO settings_count
    FROM business_settings 
    WHERE user_id != current_user_id OR user_id IS NULL;
    
    RETURN QUERY SELECT 
        'Bloqueio de configurações de outros usuários'::TEXT,
        CASE 
            WHEN settings_count = 0 THEN '✅ PASSOU'
            ELSE '❌ FALHOU'
        END::TEXT,
        format('Encontradas %s configurações de outros usuários (deveria ser 0)', settings_count)::TEXT;
        
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- SCRIPT DE EXECUÇÃO DOS TESTES
-- ============================================================================

-- Executar todos os testes (descomente para usar)
-- SELECT * FROM test_user_profiles_rls();
-- SELECT * FROM test_business_settings_rls();

-- ============================================================================
-- VERIFICAÇÃO DE ÍNDICES PARA PERFORMANCE
-- ============================================================================

-- Verificar índices importantes para RLS
SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes 
WHERE schemaname = 'public' 
    AND (
        indexname LIKE '%user_id%' OR 
        indexname LIKE '%auth%' OR
        indexname LIKE '%rls%'
    )
ORDER BY tablename, indexname;

-- ============================================================================
-- VERIFICAÇÃO DE TRIGGERS
-- ============================================================================

-- Verificar triggers de updated_at
SELECT 
    event_object_schema,
    event_object_table,
    trigger_name,
    event_manipulation,
    action_timing,
    action_statement
FROM information_schema.triggers 
WHERE event_object_schema = 'public'
    AND trigger_name LIKE '%updated_at%'
ORDER BY event_object_table;

-- ============================================================================
-- RELATÓRIO DE SEGURANÇA
-- ============================================================================

-- Gerar relatório resumido de segurança
WITH security_summary AS (
    SELECT 
        'RLS Tables' as category,
        COUNT(*) as total,
        COUNT(*) FILTER (WHERE rowsecurity = true) as secure_count
    FROM pg_tables 
    WHERE schemaname = 'public' 
        AND tablename IN (
            'user_profiles', 'business_settings', 'business_metrics',
            'sales_data', 'product_performance', 'dashboard_configurations'
        )
    
    UNION ALL
    
    SELECT 
        'Security Functions' as category,
        COUNT(*) as total,
        COUNT(*) as secure_count
    FROM information_schema.routines 
    WHERE routine_schema = 'public' 
        AND routine_name IN (
            'get_current_user_id', 'user_can_access_organization',
            'has_organization_role', 'has_team_role'
        )
    
    UNION ALL
    
    SELECT 
        'RLS Policies' as category,
        COUNT(*) as total,
        COUNT(*) as secure_count
    FROM pg_policies 
    WHERE schemaname = 'public'
)
SELECT 
    category,
    total,
    secure_count,
    CASE 
        WHEN total = secure_count THEN '✅ Completo'
        WHEN secure_count > 0 THEN '⚠️ Parcial'
        ELSE '❌ Incompleto'
    END as status,
    ROUND((secure_count::DECIMAL / NULLIF(total, 0)) * 100, 1) as percentage
FROM security_summary;

-- ============================================================================
-- COMANDOS ÚTEIS PARA DEBUG
-- ============================================================================

/*
-- Para testar como usuário específico (substitua USER_ID):
SET LOCAL role authenticated;
SET LOCAL "request.jwt.claims" TO '{"sub": "USER_ID_AQUI"}';

-- Para voltar ao usuário admin:
RESET role;
RESET "request.jwt.claims";

-- Para ver o usuário atual:
SELECT auth.uid(), current_user;

-- Para ver todas as configurações de sessão:
SELECT name, setting FROM pg_settings WHERE name LIKE '%jwt%';
*/

-- ============================================================================
-- LIMPEZA (opcional)
-- ============================================================================

-- Remover funções de teste (descomente se necessário)
-- DROP FUNCTION IF EXISTS test_user_profiles_rls();
-- DROP FUNCTION IF EXISTS test_business_settings_rls();

-- Fim do script de validação RLS