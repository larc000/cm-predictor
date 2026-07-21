create or replace function public.open_match_predictions()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.matches
  set status = 'open'
  where lower(status) = 'pending_teams'
    and team_a is not null
    and team_b is not null
    and trim(team_a) <> ''
    and trim(team_b) <> ''
    and upper(trim(team_a)) <> 'TBD'
    and upper(trim(team_b)) <> 'TBD'
    and upper(trim(team_a)) not like 'WINNER M%'
    and upper(trim(team_b)) not like 'WINNER M%'
    and upper(trim(team_a)) not like 'LOSER M%'
    and upper(trim(team_b)) not like 'LOSER M%'
    and date_time > (now() + interval '1 hour');
end;
$$;

create or replace function public.close_predictions_before_match()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.matches
  set status = 'closed'
  where lower(status) = 'open'
    and date_time <= (now() + interval '1 hour');
end;
$$;

create or replace function public.refresh_match_prediction_statuses()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.open_match_predictions();
  perform public.close_predictions_before_match();
end;
$$;

select public.refresh_match_prediction_statuses();
