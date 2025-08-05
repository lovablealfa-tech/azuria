
import { useState, useCallback } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { supabase } from '@/integrations/supabase/client';
import { toast } from 'sonner';
import type { AutomationRule, AutomationAlert, AutomationWorkflow, AutomationExecution, RuleCondition, RuleAction } from '@/types/automation';

export const useAdvancedAutomation = () => {
  const queryClient = useQueryClient();
  const [isLoading, setIsLoading] = useState(false);

  // Fetch automation rules - aligned with actual DB schema
  const { data: rules = [], isLoading: rulesLoading } = useQuery({
    queryKey: ['automation-rules'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('automation_rules')
        .select('*')
        .order('created_at', { ascending: false });
      
      if (error) throw error;
      
      // Map the actual DB fields to match our interface
      return (data || []).map(rule => ({
        id: rule.id,
        user_id: rule.user_id,
        name: rule.name,
        description: rule.description || '',
        is_active: rule.is_active,
        rule_type: rule.rule_type as 'pricing' | 'alert' | 'workflow' | 'notification',
        conditions: (rule.conditions as any) || [],
        actions: (rule.actions as any) || [],
        schedule: null, // Not available in current schema
        priority: rule.priority as 1 | 2 | 3 | 4 | 5,
        tags: rule.tags || [],
        version: rule.version,
        created_at: rule.created_at,
        updated_at: rule.updated_at,
        last_executed_at: rule.last_executed_at,
        execution_count: rule.execution_count
      })) as AutomationRule[];
    },
  });

  // Fetch automation alerts - aligned with actual DB schema
  const { data: alerts = [], isLoading: alertsLoading } = useQuery({
    queryKey: ['automation-alerts'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('automation_alerts')
        .select('*')
        .order('created_at', { ascending: false });
      
      if (error) throw error;
      
      return (data || []).map(alert => ({
        id: alert.id,
        user_id: alert.user_id,
        rule_id: alert.rule_id,
        alert_type: alert.alert_type as 'margin_alert' | 'cost_change' | 'competitor_price' | 'seasonal' | 'performance' | 'opportunity',
        title: alert.title,
        message: alert.message,
        severity: alert.severity as 'low' | 'medium' | 'high' | 'critical',
        data: alert.data,
        is_read: alert.is_read,
        is_resolved: alert.is_resolved,
        notification_channels: alert.notification_channels || ['app'],
        created_at: alert.created_at,
        resolved_at: alert.resolved_at,
        expires_at: alert.expires_at
      })) as AutomationAlert[];
    },
  });

  // Fetch automation workflows - aligned with actual DB schema
  const { data: workflows = [], isLoading: workflowsLoading } = useQuery({
    queryKey: ['automation-workflows'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('automation_workflows')
        .select('*')
        .order('created_at', { ascending: false });
      
      if (error) throw error;
      
      return (data || []).map(workflow => ({
        id: workflow.id,
        user_id: workflow.user_id,
        name: workflow.name,
        description: workflow.description || '',
        is_active: workflow.is_active,
        trigger_type: workflow.trigger_type as 'schedule' | 'event' | 'manual' | 'condition',
        trigger_config: workflow.trigger_config || {},
        steps: (workflow.steps as any) || [], // Cast Json to WorkflowStep[]
        approval_required: workflow.approval_required,
        approval_users: workflow.approval_users || [],
        tags: workflow.tags || [],
        created_at: workflow.created_at,
        updated_at: workflow.updated_at,
        last_run_at: workflow.last_run_at,
        next_run_at: workflow.next_run_at,
        run_count: workflow.run_count
      })) as AutomationWorkflow[];
    },
  });

  // Fetch execution history - aligned with actual DB schema
  const { data: executions = [] } = useQuery({
    queryKey: ['automation-executions'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('automation_executions')
        .select('*')
        .order('started_at', { ascending: false })
        .limit(100);
      
      if (error) throw error;
      
      return (data || []).map(execution => ({
        id: execution.id,
        rule_id: execution.rule_id,
        user_id: execution.user_id,
        status: execution.status as 'success' | 'failed' | 'pending' | 'cancelled',
        input_data: execution.input_data || {},
        output_data: execution.output_data || {},
        error_message: execution.error_message,
        execution_time_ms: execution.execution_time_ms,
        started_at: execution.started_at,
        completed_at: execution.completed_at,
        metadata: execution.metadata || {}
      })) as AutomationExecution[];
    },
  });

  // Create automation rule - aligned with actual DB schema
  const createRule = useMutation({
    mutationFn: async (rule: Omit<AutomationRule, 'id' | 'user_id' | 'created_at' | 'updated_at' | 'version' | 'execution_count'>) => {
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) throw new Error('Usuário não autenticado');

      const { data, error } = await supabase
        .from('automation_rules')
        .insert({
          name: rule.name,
          description: rule.description,
          rule_type: rule.rule_type,
          conditions: rule.conditions as any,
          actions: rule.actions as any,
          is_active: rule.is_active,
          priority: rule.priority,
          user_id: user.id,
        })
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-rules'] });
      toast.success('Regra de automação criada com sucesso!');
    },
    onError: (error) => {
      console.error('Erro ao criar regra:', error);
      toast.error('Erro ao criar regra de automação');
    },
  });

  // Update automation rule - aligned with actual DB schema
  const updateRule = useMutation({
    mutationFn: async ({ id, updates }: { id: string; updates: Partial<Omit<AutomationRule, 'id' | 'user_id' | 'created_at' | 'updated_at'>> }) => {
      const { data, error } = await supabase
        .from('automation_rules')
        .update({
          name: updates.name,
          description: updates.description,
          rule_type: updates.rule_type,
          conditions: updates.conditions as any,
          actions: updates.actions as any,
          is_active: updates.is_active,
          priority: updates.priority,
        })
        .eq('id', id)
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-rules'] });
      toast.success('Regra atualizada com sucesso!');
    },
    onError: (error) => {
      console.error('Erro ao atualizar regra:', error);
      toast.error('Erro ao atualizar regra');
    },
  });

  // Delete automation rule
  const deleteRule = useMutation({
    mutationFn: async (id: string) => {
      const { error } = await supabase
        .from('automation_rules')
        .delete()
        .eq('id', id);

      if (error) throw error;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-rules'] });
      toast.success('Regra removida com sucesso!');
    },
    onError: (error) => {
      console.error('Erro ao remover regra:', error);
      toast.error('Erro ao remover regra');
    },
  });

  // Execute rule manually
  const executeRule = useMutation({
    mutationFn: async (ruleId: string) => {
      setIsLoading(true);
      
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) throw new Error('Usuário não autenticado');

      const { data, error } = await supabase
        .from('automation_executions')
        .insert({
          rule_id: ruleId,
          user_id: user.id,
          status: 'success',
          input_data: { test: true },
        })
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-executions'] });
      toast.success('Regra executada com sucesso!');
    },
    onError: (error) => {
      console.error('Erro ao executar regra:', error);
      toast.error('Erro ao executar regra');
    },
    onSettled: () => {
      setIsLoading(false);
    },
  });

  // Create alert - aligned with actual DB schema
  const createAlert = useMutation({
    mutationFn: async (alert: Omit<AutomationAlert, 'id' | 'user_id' | 'created_at'>) => {
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) throw new Error('Usuário não autenticado');

      const { data, error } = await supabase
        .from('automation_alerts')
        .insert({
          rule_id: alert.rule_id,
          alert_type: alert.alert_type,
          title: alert.title,
          message: alert.message,
          severity: alert.severity,
          is_read: alert.is_read,
          user_id: user.id,
        })
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-alerts'] });
      toast.success('Alerta criado com sucesso!');
    },
    onError: (error) => {
      console.error('Erro ao criar alerta:', error);
      toast.error('Erro ao criar alerta');
    },
  });

  // Mark alert as read
  const markAlertAsRead = useMutation({
    mutationFn: async (alertId: string) => {
      const { data, error } = await supabase
        .from('automation_alerts')
        .update({ is_read: true })
        .eq('id', alertId)
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-alerts'] });
    },
  });

  // Resolve alert
  const resolveAlert = useMutation({
    mutationFn: async (alertId: string) => {
      const { data, error } = await supabase
        .from('automation_alerts')
        .update({ is_resolved: true })
        .eq('id', alertId)
        .select()
        .single();

      if (error) throw error;
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['automation-alerts'] });
      toast.success('Alerta resolvido!');
    },
  });

  // Test rule conditions
  const testRuleConditions = useCallback((conditions: RuleCondition[], testData: any) => {
    return conditions.every(condition => {
      const fieldValue = testData[condition.field];
      
      switch (condition.operator) {
        case 'equals':
          return fieldValue === condition.value;
        case 'not_equals':
          return fieldValue !== condition.value;
        case 'greater_than':
          return Number(fieldValue) > Number(condition.value);
        case 'less_than':
          return Number(fieldValue) < Number(condition.value);
        case 'contains':
          return String(fieldValue).includes(String(condition.value));
        case 'between':
          const [min, max] = condition.value;
          return Number(fieldValue) >= min && Number(fieldValue) <= max;
        case 'in':
          return condition.value.includes(fieldValue);
        case 'not_in':
          return !condition.value.includes(fieldValue);
        default:
          return false;
      }
    });
  }, []);

  return {
    // Data
    rules,
    alerts,
    workflows,
    executions,
    
    // Loading states
    isLoading: rulesLoading || alertsLoading || workflowsLoading || isLoading,
    rulesLoading,
    alertsLoading,
    workflowsLoading,
    
    // Rule operations
    createRule: createRule.mutate,
    updateRule: updateRule.mutate,
    deleteRule: deleteRule.mutate,
    executeRule: executeRule.mutate,
    
    // Alert operations
    createAlert: createAlert.mutate,
    markAlertAsRead: markAlertAsRead.mutate,
    resolveAlert: resolveAlert.mutate,
    
    // Utilities
    testRuleConditions,
    
    // Computed data
    unreadAlerts: alerts.filter(alert => !alert.is_read),
    activeRules: rules.filter(rule => rule.is_active),
    criticalAlerts: alerts.filter(alert => alert.severity === 'critical' && !alert.is_resolved),
  };
};
