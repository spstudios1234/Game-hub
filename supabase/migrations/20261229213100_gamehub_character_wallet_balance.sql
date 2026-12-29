create or replace function public.gamehub_wallet_balance() returns bigint language plpgsql security definer set search_path=public as $$
declare v_user uuid:=auth.uid(); v_balance bigint;
begin
 if v_user is null then raise exception 'Sign in first.'; end if;
 insert into public.gamehub_wallets(user_id,balance) values(v_user,1000) on conflict(user_id) do nothing;
 select balance into v_balance from public.gamehub_wallets where user_id=v_user;
 return v_balance;
end; $$;
revoke all on function public.gamehub_wallet_balance() from public;
grant execute on function public.gamehub_wallet_balance() to authenticated;