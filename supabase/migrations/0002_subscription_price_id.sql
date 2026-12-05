-- Record which Stripe price a subscription was actually bought at.
--
-- Why: before this, `subscriptions` stored only `plan`, which the webhook derives
-- from the billing *interval* ("monthly" / "annual"). A $1/month subscription and a
-- $149/month one were therefore stored identically, and nothing in the codebase
-- checked the amount. A price created by mistake in livemode could grant the full
-- entitlement with no trace of which price was charged.
--
-- This migration only records the facts. It deliberately does NOT change who gets
-- access — see the note in the webhook handler.

alter table public.subscriptions
  add column if not exists stripe_price_id text,
  add column if not exists unit_amount integer;

comment on column public.subscriptions.stripe_price_id is
  'Stripe price ID the subscription was created against, e.g. price_1ABC. Audit trail: lets a stray or mispriced price be found rather than silently granting access.';
comment on column public.subscriptions.unit_amount is
  'Amount in the smallest currency unit at the time of the event, e.g. 14900 for $149.00. Snapshot for auditing, not a source of truth for billing.';

create index if not exists subscriptions_price_idx
  on public.subscriptions(stripe_price_id);
