-- Ferme les accès ouverts du projet GAL déjà en place.
-- A exécuter dans le SQL Editor Supabase après les scripts de création.

CREATE OR REPLACE FUNCTION public.is_current_admin()
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF to_regclass('public.admins') IS NULL THEN
    RETURN false;
  END IF;
  RETURN EXISTS (
    SELECT 1
    FROM public.admins
    WHERE is_active = true
      AND (
        auth_user_id = (SELECT auth.uid())
        OR lower(email) = lower(coalesce((SELECT auth.jwt() ->> 'email'), ''))
      )
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.current_member_id()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT id::text
  FROM public.members
  WHERE auth_user_id = (SELECT auth.uid())
     OR lower(email) = lower(coalesce((SELECT auth.jwt() ->> 'email'), ''))
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.resolve_member_email(identifier text)
RETURNS text
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  digits text;
  suffix text;
  found text;
BEGIN
  IF identifier IS NULL THEN
    RETURN NULL;
  END IF;
  digits := regexp_replace(identifier, '\D', '', 'g');
  suffix := right(digits, 9);
  IF length(suffix) < 9 THEN
    RETURN NULL;
  END IF;
  SELECT email INTO found
  FROM public.members
  WHERE right(regexp_replace(coalesce(phone, ''), '\D', '', 'g'), 9) = suffix
  LIMIT 1;
  RETURN found;
END;
$$;

REVOKE ALL ON FUNCTION public.is_current_admin() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.current_member_id() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.resolve_member_email(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_current_admin() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.current_member_id() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.resolve_member_email(text) TO anon, authenticated, service_role;

ALTER TABLE public.members DROP COLUMN IF EXISTS password;

DO $$
DECLARE
  r record;
BEGIN
  FOR r IN
    SELECT policyname, tablename
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = ANY (ARRAY[
        'videos','formations','machines','blog_posts','newsletter_subscribers',
        'contact_messages','machine_reservations','formation_reservations',
        'members','projects','messages','announcements','chatbot_conversations',
        'chatbot_knowledge','admins','notifications','newsletter_notifications_log',
        'site_visits'
      ])
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', r.policyname, r.tablename);
  END LOOP;
END $$;

CREATE POLICY "Lecture publique videos" ON videos FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Ecriture admin videos" ON videos FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Lecture publique formations" ON formations FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Ecriture admin formations" ON formations FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Lecture publique machines" ON machines FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Ecriture admin machines" ON machines FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Lecture publique blog" ON blog_posts FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Ecriture admin blog" ON blog_posts FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());

CREATE POLICY "Inscription newsletter publique" ON newsletter_subscribers FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Lecture newsletter admin" ON newsletter_subscribers FOR SELECT TO authenticated USING (public.is_current_admin());
CREATE POLICY "Suppression newsletter admin" ON newsletter_subscribers FOR DELETE TO authenticated USING (public.is_current_admin());

CREATE POLICY "Envoi contact public" ON contact_messages FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Lecture contacts admin" ON contact_messages FOR SELECT TO authenticated USING (public.is_current_admin());
CREATE POLICY "Modification contacts admin" ON contact_messages FOR UPDATE TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Suppression contacts admin" ON contact_messages FOR DELETE TO authenticated USING (public.is_current_admin());

CREATE POLICY "Creation reservation machine" ON machine_reservations FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Lecture reservations machines admin" ON machine_reservations FOR SELECT TO authenticated USING (public.is_current_admin());
CREATE POLICY "Modification reservations machines admin" ON machine_reservations FOR UPDATE TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Suppression reservations machines admin" ON machine_reservations FOR DELETE TO authenticated USING (public.is_current_admin());

CREATE POLICY "Creation inscription formation" ON formation_reservations FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Lecture inscriptions formations admin" ON formation_reservations FOR SELECT TO authenticated USING (public.is_current_admin());
CREATE POLICY "Modification inscriptions formations admin" ON formation_reservations FOR UPDATE TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Suppression inscriptions formations admin" ON formation_reservations FOR DELETE TO authenticated USING (public.is_current_admin());

CREATE POLICY "Membre lit sa fiche" ON members FOR SELECT TO authenticated USING (id::text = public.current_member_id());
CREATE POLICY "Admin gere les membres" ON members FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());

CREATE POLICY "Membres lisent les projets" ON projects FOR SELECT TO authenticated USING (true);
CREATE POLICY "Admin gere les projets" ON projects FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());

CREATE POLICY "Lecture messages autorises" ON messages FOR SELECT TO authenticated
  USING (public.is_current_admin() OR recipient_id = 'all' OR recipient_id = public.current_member_id());
CREATE POLICY "Membre met a jour ses messages" ON messages FOR UPDATE TO authenticated
  USING (public.is_current_admin() OR recipient_id = 'all' OR recipient_id = public.current_member_id())
  WITH CHECK (public.is_current_admin() OR recipient_id = 'all' OR recipient_id = public.current_member_id());
CREATE POLICY "Admin cree les messages" ON messages FOR INSERT TO authenticated WITH CHECK (public.is_current_admin());
CREATE POLICY "Admin supprime les messages" ON messages FOR DELETE TO authenticated USING (public.is_current_admin());

CREATE POLICY "Membres lisent les annonces" ON announcements FOR SELECT TO authenticated USING (true);
CREATE POLICY "Admin gere les annonces" ON announcements FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());

CREATE POLICY "Admin gere les conversations" ON chatbot_conversations FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());
CREATE POLICY "Lecture publique connaissances" ON chatbot_knowledge FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Admin gere les connaissances" ON chatbot_knowledge FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin());

DO $$
BEGIN
  IF to_regclass('public.admins') IS NOT NULL THEN
    EXECUTE 'CREATE POLICY "Admin lit les comptes admin" ON public.admins FOR SELECT TO authenticated USING (public.is_current_admin() OR lower(email) = lower(coalesce((SELECT auth.jwt() ->> ''email''), '''')))';
    EXECUTE 'CREATE POLICY "Admin modifie les comptes admin" ON public.admins FOR ALL TO authenticated USING (public.is_current_admin()) WITH CHECK (public.is_current_admin())';
  END IF;
  IF to_regclass('public.notifications') IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_schema = 'public' AND table_name = 'notifications' AND column_name = 'user_id'
    ) THEN
      ALTER TABLE public.notifications
        ADD COLUMN user_id uuid REFERENCES public.members(id) ON DELETE CASCADE;
    END IF;
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_schema = 'public' AND table_name = 'notifications' AND column_name = 'is_read'
    ) THEN
      ALTER TABLE public.notifications
        ADD COLUMN is_read boolean DEFAULT false;
    END IF;
    EXECUTE 'DROP POLICY IF EXISTS "Lecture notifications" ON public.notifications';
    EXECUTE 'DROP POLICY IF EXISTS "Marquer comme lu" ON public.notifications';
    EXECUTE 'DROP POLICY IF EXISTS "Insertion notifications admin" ON public.notifications';
    EXECUTE 'CREATE POLICY "Lecture notifications" ON public.notifications FOR SELECT TO authenticated USING (public.is_current_admin() OR user_id IS NULL OR user_id::text = public.current_member_id())';
    EXECUTE 'CREATE POLICY "Marquer comme lu" ON public.notifications FOR UPDATE TO authenticated USING (public.is_current_admin() OR user_id::text = public.current_member_id()) WITH CHECK (public.is_current_admin() OR user_id::text = public.current_member_id())';
    EXECUTE 'CREATE POLICY "Insertion notifications admin" ON public.notifications FOR INSERT TO authenticated WITH CHECK (public.is_current_admin())';
  END IF;
  IF to_regclass('public.newsletter_notifications_log') IS NOT NULL THEN
    EXECUTE 'CREATE POLICY "Lecture newsletter log admin" ON public.newsletter_notifications_log FOR SELECT TO authenticated USING (public.is_current_admin())';
    EXECUTE 'CREATE POLICY "Insertion newsletter log admin" ON public.newsletter_notifications_log FOR INSERT TO authenticated WITH CHECK (public.is_current_admin())';
  END IF;
  IF to_regclass('public.site_visits') IS NOT NULL THEN
    EXECUTE 'CREATE POLICY "Insertion publique site_visits" ON public.site_visits FOR INSERT TO anon, authenticated WITH CHECK (true)';
    EXECUTE 'CREATE POLICY "Lecture site_visits admin" ON public.site_visits FOR SELECT TO authenticated USING (public.is_current_admin())';
  END IF;
END $$;

DROP POLICY IF EXISTS "Téléversement public" ON storage.objects;
DROP POLICY IF EXISTS "Modification et suppression publique" ON storage.objects;
DROP POLICY IF EXISTS "Televersement admin" ON storage.objects;
DROP POLICY IF EXISTS "Modification admin" ON storage.objects;
DROP POLICY IF EXISTS "Suppression admin" ON storage.objects;
CREATE POLICY "Televersement admin" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'uploads' AND public.is_current_admin());
CREATE POLICY "Modification admin" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'uploads' AND public.is_current_admin()) WITH CHECK (bucket_id = 'uploads' AND public.is_current_admin());
CREATE POLICY "Suppression admin" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'uploads' AND public.is_current_admin());

-- Rejoue les fonctions de création de compte : voir supabase-RPC-CREATE-USER.sql
-- Elles doivent refuser tout appel qui n'est pas un admin connecté.
