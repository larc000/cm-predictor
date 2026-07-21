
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
