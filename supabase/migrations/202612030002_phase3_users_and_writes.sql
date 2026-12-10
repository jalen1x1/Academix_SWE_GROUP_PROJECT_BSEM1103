create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, identifier, display_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'identifier', new.email),
    coalesce(new.raw_user_meta_data->>'display_name', new.email),
    new.email
  )
  on conflict (id) do update
  set email = excluded.email,
      display_name = coalesce(public.users.display_name, excluded.display_name),
      updated_at = now();
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert or update of email on auth.users
  for each row execute function public.handle_new_auth_user();

create policy level_admin_write on public.academic_levels for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy session_admin_write on public.academic_sessions for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy semester_admin_write on public.semesters for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy calendar_admin_write on public.academic_calendar for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy student_admin_write on public.students for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy lecturer_admin_write on public.lecturers for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy officer_admin_write on public.examination_officers for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy prerequisite_admin_write on public.course_prerequisites for all using (
  exists (
    select 1
    from public.courses c
    where c.id = course_prerequisites.course_id
      and public.has_role('system_administrator', c.institution_id)
  )
) with check (
  exists (
    select 1
    from public.courses c
    where c.id = course_prerequisites.course_id
      and public.has_role('system_administrator', c.institution_id)
  )
);

create policy institution_admin_write on public.institutions for all using (
  public.has_role('system_administrator', id)
) with check (
  public.has_role('system_administrator', id)
);

create policy user_profile_update on public.users for update using (
  id = auth.uid()
) with check (
  id = auth.uid()
  and institution_id is not distinct from (
    select institution_id from public.users where id = auth.uid()
  )
);

create policy user_role_admin_write on public.user_roles for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy institution_users_admin_read on public.users for select using (
  public.has_role('system_administrator', institution_id)
);
