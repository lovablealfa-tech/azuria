
import React, { Component, ErrorInfo, ReactNode } from 'react';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { AlertTriangle, RefreshCw, Send, Bug } from 'lucide-react';
import { toast } from 'sonner';

interface Props {
  children: ReactNode;
  fallback?: React.ComponentType<{ error: Error; retry: () => void; reportError: () => void }>;
  onError?: (error: Error, errorInfo: ErrorInfo) => void;
  context?: string;
}

interface State {
  hasError: boolean;
  error: Error | null;
  errorInfo: ErrorInfo | null;
  retryCount: number;
}

class AdvancedErrorBoundary extends Component<Props, State> {
  private maxRetries = 3;
  private retryTimeouts: NodeJS.Timeout[] = [];

  constructor(props: Props) {
    super(props);
    this.state = {
      hasError: false,
      error: null,
      errorInfo: null,
      retryCount: 0
    };
  }

  static getDerivedStateFromError(error: Error): Partial<State> {
    return {
      hasError: true,
      error
    };
  }

  componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    const context = this.props.context || 'Componente desconhecido';
    
    // Log estruturado para monitoramento
    console.error(`[ErrorBoundary:${context}]`, {
      error: error.message,
      stack: error.stack,
      componentStack: errorInfo.componentStack,
      timestamp: new Date().toISOString(),
      retryCount: this.state.retryCount,
      userAgent: navigator.userAgent
    });

    this.setState({
      error,
      errorInfo,
    });

    // Callback customizado se fornecido
    this.props.onError?.(error, errorInfo);

    // Auto-retry para erros temporários
    this.attemptAutoRetry(error);
  }

  private attemptAutoRetry = (error: Error) => {
    // Lista de erros que podem ser temporários
    const retryableErrors = [
      'ChunkLoadError',
      'Loading chunk',
      'Network error',
      'Failed to fetch'
    ];

    const isRetryable = retryableErrors.some(pattern => 
      error.message.includes(pattern) || error.name.includes(pattern)
    );

    if (isRetryable && this.state.retryCount < this.maxRetries) {
      const retryDelay = Math.pow(2, this.state.retryCount) * 1000; // Backoff exponencial
      
      toast.info(`Tentando recuperar automaticamente... (${this.state.retryCount + 1}/${this.maxRetries})`, {
        duration: retryDelay
      });

      const timeout = setTimeout(() => {
        this.handleRetry();
      }, retryDelay);

      this.retryTimeouts.push(timeout);
    }
  };

  private handleRetry = () => {
    this.setState(prevState => ({
      hasError: false,
      error: null,
      errorInfo: null,
      retryCount: prevState.retryCount + 1
    }));

    toast.success('Componente recuperado com sucesso!');
  };

  private handleManualRetry = () => {
    // Limpar timeouts automáticos
    this.retryTimeouts.forEach(timeout => clearTimeout(timeout));
    this.retryTimeouts = [];
    
    this.handleRetry();
  };

  private handleReportError = () => {
    const { error, errorInfo } = this.state;
    const context = this.props.context || 'Componente desconhecido';
    
    if (error && errorInfo) {
      // Em produção, você enviaria isso para um serviço de monitoramento
      const errorReport = {
        context,
        message: error.message,
        stack: error.stack,
        componentStack: errorInfo.componentStack,
        timestamp: new Date().toISOString(),
        url: window.location.href,
        userAgent: navigator.userAgent
      };

      console.log('Error Report:', errorReport);
      
      // Simular envio do relatório
      toast.success('Relatório de erro enviado! Obrigado pelo feedback.');
    }
  };

  componentWillUnmount() {
    // Limpar timeouts ao desmontar
    this.retryTimeouts.forEach(timeout => clearTimeout(timeout));
  }

  render() {
    if (this.state.hasError) {
      const { fallback: Fallback } = this.props;
      
      if (Fallback && this.state.error) {
        return (
          <Fallback 
            error={this.state.error} 
            retry={this.handleManualRetry}
            reportError={this.handleReportError}
          />
        );
      }

      const context = this.props.context || 'aplicação';
      const isRetryLimitReached = this.state.retryCount >= this.maxRetries;

      return (
        <div className="min-h-[300px] flex items-center justify-center p-4">
          <Card className="w-full max-w-lg">
            <CardHeader className="text-center">
              <div className="mx-auto mb-4 flex h-12 w-12 items-center justify-center rounded-full bg-red-100">
                <AlertTriangle className="h-6 w-6 text-red-600" />
              </div>
              <CardTitle className="text-lg">Ops! Algo deu errado</CardTitle>
              <CardDescription>
                Ocorreu um erro no {context}. 
                {!isRetryLimitReached && ' Tentando recuperar automaticamente...'}
              </CardDescription>
            </CardHeader>
            
            <CardContent className="space-y-4">
              {process.env.NODE_ENV === 'development' && this.state.error && (
                <div className="text-xs text-gray-600 bg-gray-50 p-3 rounded border">
                  <div className="font-semibold mb-1">Erro:</div>
                  <div className="mb-2">{this.state.error.message}</div>
                  {this.state.retryCount > 0 && (
                    <div className="text-blue-600">
                      Tentativas de recuperação: {this.state.retryCount}/{this.maxRetries}
                    </div>
                  )}
                </div>
              )}
              
              <div className="flex flex-col sm:flex-row gap-2">
                <Button 
                  onClick={this.handleManualRetry} 
                  className="flex-1"
                  disabled={this.state.retryCount >= this.maxRetries}
                >
                  <RefreshCw className="h-4 w-4 mr-2" />
                  Tentar Novamente
                </Button>
                
                <Button 
                  onClick={this.handleReportError}
                  variant="outline" 
                  className="flex-1"
                >
                  <Send className="h-4 w-4 mr-2" />
                  Reportar Erro
                </Button>
              </div>
              
              <Button 
                onClick={() => window.location.reload()} 
                variant="secondary"
                className="w-full"
              >
                <Bug className="h-4 w-4 mr-2" />
                Recarregar Página
              </Button>
            </CardContent>
          </Card>
        </div>
      );
    }

    return this.props.children;
  }
}

export default AdvancedErrorBoundary;
