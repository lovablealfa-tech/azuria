import { useEffect, useState } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import { supabase } from "@/integrations/supabase/client";
import { useToast } from "@/hooks/use-toast";
import { Loader2, CheckCircle, XCircle } from "lucide-react";
import { Card, CardContent } from "@/components/ui/card";
import Layout from "@/components/layout/Layout";

export default function AuthCallback() {
  const [status, setStatus] = useState<'loading' | 'success' | 'error'>('loading');
  const [message, setMessage] = useState('Finalizando autenticação...');
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const { toast } = useToast();

  useEffect(() => {
    const handleAuthCallback = async () => {
      try {
        // Verificar se há erro nos parâmetros da URL
        const error = searchParams.get('error');
        const errorDescription = searchParams.get('error_description');
        
        if (error) {
          console.error('Erro OAuth:', error, errorDescription);
          setStatus('error');
          
          let userMessage = 'Erro na autenticação';
          if (error === 'access_denied') {
            userMessage = 'Acesso negado. Você cancelou o login.';
          } else if (errorDescription) {
            userMessage = errorDescription;
          }
          
          setMessage(userMessage);
          
          toast({
            title: "Erro na autenticação",
            description: userMessage,
            variant: "destructive",
          });
          
          // Redirecionar para login após 3 segundos
          setTimeout(() => {
            navigate('/login');
          }, 3000);
          
          return;
        }

        // Processar callback de autenticação
        const { data, error: authError } = await supabase.auth.getSession();
        
        if (authError) {
          console.error('Erro ao obter sessão:', authError);
          setStatus('error');
          setMessage('Erro ao processar autenticação');
          
          toast({
            title: "Erro na autenticação",
            description: "Não foi possível processar a autenticação",
            variant: "destructive",
          });
          
          setTimeout(() => {
            navigate('/login');
          }, 3000);
          
          return;
        }

        if (data.session) {
          console.log('✅ Usuário autenticado:', data.session.user.email);
          setStatus('success');
          setMessage('Autenticação realizada com sucesso!');
          
          toast({
            title: "Login realizado!",
            description: `Bem-vindo, ${data.session.user.user_metadata?.full_name || data.session.user.email}!`,
          });
          
          // Redirecionar para a página principal após 2 segundos
          setTimeout(() => {
            navigate('/calculadora-simples');
          }, 2000);
        } else {
          console.log('❌ Nenhuma sessão encontrada');
          setStatus('error');
          setMessage('Nenhuma sessão de autenticação encontrada');
          
          setTimeout(() => {
            navigate('/login');
          }, 3000);
        }
      } catch (error) {
        console.error('Erro no callback de autenticação:', error);
        setStatus('error');
        setMessage('Erro inesperado durante a autenticação');
        
        toast({
          title: "Erro inesperado",
          description: "Ocorreu um erro durante a autenticação",
          variant: "destructive",
        });
        
        setTimeout(() => {
          navigate('/login');
        }, 3000);
      }
    };

    handleAuthCallback();
  }, [navigate, searchParams, toast]);

  const getIcon = () => {
    switch (status) {
      case 'loading':
        return <Loader2 className="h-12 w-12 animate-spin text-brand-600" />;
      case 'success':
        return <CheckCircle className="h-12 w-12 text-green-600" />;
      case 'error':
        return <XCircle className="h-12 w-12 text-red-600" />;
      default:
        return <Loader2 className="h-12 w-12 animate-spin text-brand-600" />;
    }
  };

  const getStatusColor = () => {
    switch (status) {
      case 'loading':
        return 'text-brand-600';
      case 'success':
        return 'text-green-600';
      case 'error':
        return 'text-red-600';
      default:
        return 'text-brand-600';
    }
  };

  return (
    <Layout>
      <div className="min-h-screen bg-gradient-to-br from-brand-50 via-white to-blue-50 dark:from-gray-900 dark:via-gray-800 dark:to-blue-900 flex items-center justify-center py-12 px-4">
        <Card className="w-full max-w-md border-0 shadow-2xl bg-white/80 dark:bg-gray-800/80 backdrop-blur-xl">
          <CardContent className="p-8">
            <div className="text-center space-y-6">
              {/* Ícone de status */}
              <div className="flex justify-center">
                {getIcon()}
              </div>
              
              {/* Título */}
              <div>
                <h1 className="text-2xl font-bold text-gray-900 dark:text-white mb-2">
                  {status === 'loading' && 'Processando...'}
                  {status === 'success' && 'Sucesso!'}
                  {status === 'error' && 'Erro na Autenticação'}
                </h1>
                
                <p className={`text-lg ${getStatusColor()}`}>
                  {message}
                </p>
              </div>
              
              {/* Informações adicionais */}
              <div className="text-sm text-gray-500 dark:text-gray-400">
                {status === 'loading' && (
                  <p>Aguarde enquanto processamos sua autenticação...</p>
                )}
                {status === 'success' && (
                  <p>Você será redirecionado automaticamente em alguns segundos.</p>
                )}
                {status === 'error' && (
                  <p>Você será redirecionado para a página de login em alguns segundos.</p>
                )}
              </div>
              
              {/* Botão manual (apenas em caso de erro) */}
              {status === 'error' && (
                <div className="pt-4">
                  <button
                    onClick={() => navigate('/login')}
                    className="text-brand-600 hover:text-brand-700 underline text-sm"
                  >
                    Voltar para o login
                  </button>
                </div>
              )}
            </div>
          </CardContent>
        </Card>
      </div>
    </Layout>
  );
}