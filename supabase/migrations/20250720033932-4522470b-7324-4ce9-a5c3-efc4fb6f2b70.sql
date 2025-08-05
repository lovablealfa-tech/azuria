
-- Fix security warnings: Add search_path to remaining functions for security

-- Fix function search_path for clean_expired_ai_cache
CREATE OR REPLACE FUNCTION public.clean_expired_ai_cache()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
BEGIN
  DELETE FROM public.ai_cache 
  WHERE expires_at < now();
END;
$function$;

-- Fix function search_path for update_business_kpis_updated_at
CREATE OR REPLACE FUNCTION public.update_business_kpis_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$function$;

-- Fix function search_path for clean_expired_sessions
CREATE OR REPLACE FUNCTION public.clean_expired_sessions()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
BEGIN
  UPDATE public.security_sessions 
  SET is_active = false 
  WHERE expires_at < now() AND is_active = true;
END;
$function$;

-- Fix function search_path for log_security_event
CREATE OR REPLACE FUNCTION public.log_security_event(_user_id uuid, _action text, _category text, _details jsonb DEFAULT '{}'::jsonb, _risk_level text DEFAULT 'low'::text, _success boolean DEFAULT true, _error_message text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
DECLARE
  log_id UUID;
BEGIN
  INSERT INTO public.audit_logs (
    user_id, action, category, details, risk_level, success, error_message
  ) VALUES (
    _user_id, _action, _category, _details, _risk_level, _success, _error_message
  ) RETURNING id INTO log_id;
  
  RETURN log_id;
END;
$function$;
