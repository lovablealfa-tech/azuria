import { supabase } from "@/integrations/supabase/client";
import { AuditLog } from "@/types/auditLogs";

export class AuditLogService {
  /**
   * Log security event to server-side audit_logs table
   */
  static async logSecurityEvent(
    action: string,
    category: 'auth' | 'calculation' | 'settings' | 'data' | 'security',
    details: Record<string, any> = {},
    riskLevel: 'low' | 'medium' | 'high' = 'low'
  ): Promise<void> {
    try {
      const { data: { user } } = await supabase.auth.getUser();
      
      if (!user) {
        console.warn('🔒 Cannot log audit event: No authenticated user');
        return;
      }

      // Get additional context
      const ipAddress = await this.getClientIP();
      const userAgent = navigator.userAgent;
      const timestamp = new Date().toISOString();

      const auditLog = {
        user_id: user.id,
        action,
        category,
        details: {
          ...details,
          timestamp,
          url: window.location.href,
          referrer: document.referrer
        },
        risk_level: riskLevel,
        ip_address: ipAddress,
        user_agent: userAgent,
        success: true
      };

      const { error } = await supabase
        .from('audit_logs')
        .insert(auditLog);

      if (error) {
        console.error('🔒 Failed to log audit event:', error);
        // Fallback to local storage for critical events
        this.fallbackLocalLog(auditLog);
      } else {
        console.log('🔒 Audit event logged:', { action, category, riskLevel });
      }
    } catch (error) {
      console.error('🔒 Error logging security event:', error);
      // Fallback to local storage
      this.fallbackLocalLog({ action, category, details, riskLevel });
    }
  }

  /**
   * Log authentication events
   */
  static async logAuthEvent(
    event: 'login' | 'logout' | 'register' | 'password_reset' | 'failed_login',
    details: Record<string, any> = {},
    success: boolean = true
  ): Promise<void> {
    const riskLevel = success ? 'low' : 'medium';
    await this.logSecurityEvent(event, 'auth', details, riskLevel);
  }

  /**
   * Log data access events
   */
  static async logDataAccess(
    action: string,
    resourceType: string,
    resourceId?: string,
    details: Record<string, any> = {}
  ): Promise<void> {
    await this.logSecurityEvent(
      action,
      'data',
      {
        resourceType,
        resourceId,
        ...details
      },
      'low'
    );
  }

  /**
   * Log security violations
   */
  static async logSecurityViolation(
    violationType: string,
    details: Record<string, any> = {}
  ): Promise<void> {
    await this.logSecurityEvent(
      `security_violation_${violationType}`,
      'security',
      details,
      'high'
    );
  }

  /**
   * Get client IP address (best effort)
   */
  private static async getClientIP(): Promise<string | null> {
    try {
      // This is a basic implementation - in production you might want to use a more reliable service
      const response = await fetch('https://api.ipify.org?format=json', {
        timeout: 2000
      } as any);
      const data = await response.json();
      return data.ip;
    } catch {
      return null;
    }
  }

  /**
   * Fallback logging to localStorage when server logging fails
   */
  private static fallbackLocalLog(logData: any): void {
    try {
      const fallbackLogs = JSON.parse(localStorage.getItem('fallback_audit_logs') || '[]');
      fallbackLogs.push({
        ...logData,
        timestamp: new Date().toISOString(),
        fallback: true
      });
      
      // Keep only last 100 fallback logs
      if (fallbackLogs.length > 100) {
        fallbackLogs.splice(0, fallbackLogs.length - 100);
      }
      
      localStorage.setItem('fallback_audit_logs', JSON.stringify(fallbackLogs));
    } catch (error) {
      console.error('🔒 Failed to save fallback audit log:', error);
    }
  }

  /**
   * Sync fallback logs to server when connection is restored
   */
  static async syncFallbackLogs(): Promise<void> {
    try {
      const fallbackLogs = JSON.parse(localStorage.getItem('fallback_audit_logs') || '[]');
      
      if (fallbackLogs.length === 0) return;

      console.log(`🔒 Syncing ${fallbackLogs.length} fallback audit logs...`);

      for (const log of fallbackLogs) {
        try {
          const { error } = await supabase
            .from('audit_logs')
            .insert({
              ...log,
              details: {
                ...log.details,
                synced_from_fallback: true
              }
            });

          if (error) {
            console.error('🔒 Failed to sync fallback log:', error);
            break; // Stop syncing if we hit an error
          }
        } catch (syncError) {
          console.error('🔒 Error syncing individual log:', syncError);
        }
      }

      // Clear synced logs
      localStorage.removeItem('fallback_audit_logs');
      console.log('🔒 Fallback logs synced successfully');
    } catch (error) {
      console.error('🔒 Error syncing fallback logs:', error);
    }
  }
}
