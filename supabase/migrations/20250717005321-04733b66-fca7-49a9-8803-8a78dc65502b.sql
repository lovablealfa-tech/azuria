-- Fix security warnings: Add search_path to all functions for security

-- Fix function search_path for create_collaboration_notification
CREATE OR REPLACE FUNCTION public.create_collaboration_notification(_user_id uuid, _type text, _title text, _message text, _related_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
DECLARE
  notification_id UUID;
BEGIN
  INSERT INTO public.collaboration_notifications (user_id, type, title, message, related_id)
  VALUES (_user_id, _type, _title, _message, _related_id)
  RETURNING id INTO notification_id;
  
  RETURN notification_id;
END;
$function$;

-- Fix function search_path for update_multi_tenant_updated_at
CREATE OR REPLACE FUNCTION public.update_multi_tenant_updated_at()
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

-- Fix function search_path for update_modified_column
CREATE OR REPLACE FUNCTION public.update_modified_column()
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

-- Fix function search_path for update_template_rating
CREATE OR REPLACE FUNCTION public.update_template_rating()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
BEGIN
  UPDATE public.calculation_templates 
  SET rating = (
    SELECT COALESCE(AVG(rating), 0)
    FROM public.template_reviews 
    WHERE template_id = COALESCE(NEW.template_id, OLD.template_id)
  )
  WHERE id = COALESCE(NEW.template_id, OLD.template_id);
  
  RETURN COALESCE(NEW, OLD);
END;
$function$;

-- Fix function search_path for update_calculation_history_updated_at
CREATE OR REPLACE FUNCTION public.update_calculation_history_updated_at()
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

-- Fix function search_path for update_business_settings_updated_at
CREATE OR REPLACE FUNCTION public.update_business_settings_updated_at()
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

-- Fix function search_path for increment_template_downloads
CREATE OR REPLACE FUNCTION public.increment_template_downloads()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
BEGIN
  UPDATE public.calculation_templates 
  SET downloads_count = downloads_count + 1
  WHERE id = NEW.template_id;
  
  RETURN NEW;
END;
$function$;

-- Fix function search_path for update_calculation_comments_updated_at
CREATE OR REPLACE FUNCTION public.update_calculation_comments_updated_at()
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

-- Fix function search_path for update_automation_updated_at
CREATE OR REPLACE FUNCTION public.update_automation_updated_at()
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