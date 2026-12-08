-- ==========================================================
-- FOUND · v36 · CADA PERSONA PUEDE BORRAR SU PROPIA CUENTA (RGPD)
-- Pégalo en Supabase > SQL Editor > New query > Run.
-- Se puede ejecutar varias veces sin problema.
--
-- Borra la cuenta de quien llama y, en cascada, todo lo suyo:
-- perfil, gustos, guardados, marcas que sigue y, si es una marca,
-- sus prendas, estadísticas y mensajes. También su solicitud de marca.
-- Las fotos las borra antes la web (cada uno puede borrar las de su carpeta).
-- Una cuenta de Creador NO se puede borrar así (para no quedarse sin Creador).
-- ==========================================================

create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = public, auth as $$
declare
  v_uid   uuid := auth.uid();
  v_email text;
begin
  if v_uid is null then raise exception 'FOUND_SIN_SESION'; end if;
  if exists (select 1 from public.profiles where id = v_uid and role = 'admin') then
    raise exception 'FOUND_CREADOR_NO_SE_BORRA';
  end if;
  select email into v_email from auth.users where id = v_uid;
  if v_email is not null then
    delete from public.brand_applications where lower(email) = lower(v_email);
  end if;
  delete from auth.users where id = v_uid;
end $$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

notify pgrst, 'reload schema';
