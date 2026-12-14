-- Ear tag test data for the Cattle API database in the local lis-dev stack.
-- Local only: never run it against a shared environment.
-- Run it with `npm run seed:local-eartags` once lis-dev is up.
--
-- The register a cattle birth journey gets a holding's unallocated ear tags from the Cattle API
-- (register BFF -> GET /v1/holdings/{cph}/ear-tags?status=NEW), which reads eartag.eartag.
-- lis-dev starts with that table empty, so the calf ear tag lookup suggests nothing until this has run.
--
-- Safe to re-run: every tag below is reset to the status given here. A trigger records each status
-- change in eartag.eartag_history. Any other tag on these holdings is deleted, so a tag taken out of
-- this file doesn't stay behind in the lookup (the Cattle API never adds tags, it only changes them). Tags are stored the way the API stores them: no spaces, upper case,
-- so the pre-2000 tag "UK AB1234 00123" is UKAB123400123.
--
-- Status ids: 1 NEW, 2 CANCELLED, 3 USED, 4 DEAD. Order type 1 is CONVENTIONAL.
-- Only NEW tags are unallocated, so only they appear in the calf ear tag lookup.
--
-- Every birth scenario, and every Examples row, picks its own calf ear tag, so no two tests share
-- one. Each birth feature runs on its own holding (its @holding tag), so features can run in
-- parallel without sharing a draft, and owns a block of 99 tags there. Give a new scenario the
-- next unused tag in its feature's block:
--   22/001/0001  UK324537110001-099  register.a.cattle.birth.feature
--   22/005/0005  UK324790100001-099  register.a.cattle.birth.validation.feature
--   22/006/0006  UK324791100001-099  register.a.cattle.birth.date.picker.feature (uses none yet)
--   22/007/0007  UK324792100001-099  register.a.cattle.birth.limit.feature (uses 001-050)
-- A new birth feature takes a free holding below (22/002, 22/003 or 22/004). Those are also
-- opened by the cattle on holding and error page tests, which is why 22/005 to 22/007 went first.
--
-- Holding 22/001/0001 (the single holding user, Oakfield Farmer: a herd of 35 with many cows):
--   UK324537110001-099  NEW (register.a.cattle.birth.feature)
--   UK324537100001-10   NEW (not used by the tests, e.g. for trying the journey by hand)
--   UK324537100011      CANCELLED
--   UK324537100012      USED
--   UK324537100013      DEAD
--   IE123456789012, FR123456789012, DE123456789012  NEW (EU imports)
--   UKAB123400123       NEW (pre-2000 UK)
--                       (the EU import and pre-2000 tags are calf tags in register.a.cattle.birth.feature)
--   UK324537200001-012  a mix of states in one range, as real stock is: NEW 001, 003, 005, 007,
--                       010, 012; USED 002, 008, 009; CANCELLED 004, 011; DEAD 006
--                       (register.a.cattle.birth.feature checks a search over the range offers
--                       only the NEW ones. It only searches: no calf takes these tags)
-- Holdings 22/002/0002 to 22/007/0007 (the multiple holdings user, Fairfield Farmer, CUST0002 in
-- lis-fake-service). Each has one cow to be the dam. Tags use each holding's herd mark:
--   22/002/0002  UK324787100001-099  NEW
--   22/003/0003  UK324788100001-099  NEW
--   22/004/0004  UK324789100001-099  NEW
--   22/005/0005  UK324790100001-099  NEW (register.a.cattle.birth.validation.feature, dam UK200000000016)
--                UK324790190001      CANCELLED, UK324790190002 USED, UK324790190003 DEAD
--                                    (the validation feature checks they aren't offered for a calf)
--   22/006/0006  UK324791100001-099  NEW (register.a.cattle.birth.date.picker.feature, dam UK200000000017)
--   22/007/0007  UK324792100001-099  NEW (register.a.cattle.birth.limit.feature, dam UK200000000018)
-- Holding 03/202/0021 (register BFF API tests):
--   UK324798100001-10  NEW
-- Holding 22/099/0099 ("Empty Holding", no keeper: only the ear tag API tests use it,
-- cattle.api.ear.tags.feature and cattle.register.bff.data.feature):
--   UK324797100001-003  NEW
--   UK324797100004      NEW, marked USED by the "use" scenario on every run
--   UK324797100011      CANCELLED
--   UK324797100012      USED
--   UK324797100013      DEAD

with seed (tag, status, cph, herd, status_reason) as (
    select 'UK3245371' || lpad(cast(n as text), 5, '0'), 1, '22/001/0001', '324537', null
    from generate_series(1, 10) as n
    union all
    select 'UK32453711' || lpad(cast(n as text), 4, '0'), 1, '22/001/0001', '324537', null
    from generate_series(1, 99) as n
    union all
    values ('UK324537100011', 2, '22/001/0001', '324537', 'Lost'),
           ('UK324537100012', 3, '22/001/0001', '324537', null),
           ('UK324537100013', 4, '22/001/0001', '324537', null),
           ('IE123456789012', 1, '22/001/0001', null, null),
           ('FR123456789012', 1, '22/001/0001', null, null),
           ('DE123456789012', 1, '22/001/0001', null, null),
           ('UKAB123400123', 1, '22/001/0001', null, null),
           ('UK324537200001', 1, '22/001/0001', '324537', null),
           ('UK324537200002', 3, '22/001/0001', '324537', null),
           ('UK324537200003', 1, '22/001/0001', '324537', null),
           ('UK324537200004', 2, '22/001/0001', '324537', 'Lost'),
           ('UK324537200005', 1, '22/001/0001', '324537', null),
           ('UK324537200006', 4, '22/001/0001', '324537', null),
           ('UK324537200007', 1, '22/001/0001', '324537', null),
           ('UK324537200008', 3, '22/001/0001', '324537', null),
           ('UK324537200009', 3, '22/001/0001', '324537', null),
           ('UK324537200010', 1, '22/001/0001', '324537', null),
           ('UK324537200011', 2, '22/001/0001', '324537', 'Damaged'),
           ('UK324537200012', 1, '22/001/0001', '324537', null)
    union all
    select 'UK' || holding.herd || '1' || lpad(cast(n as text), 5, '0'), 1, holding.cph, holding.herd, null
    from (values ('22/002/0002', '324787'),
                 ('22/003/0003', '324788'),
                 ('22/004/0004', '324789'),
                 ('22/005/0005', '324790'),
                 ('22/006/0006', '324791'),
                 ('22/007/0007', '324792')) as holding (cph, herd)
         cross join generate_series(1, 99) as n
    union all
    values ('UK324790190001', 2, '22/005/0005', '324790', 'Lost'),
           ('UK324790190002', 3, '22/005/0005', '324790', null),
           ('UK324790190003', 4, '22/005/0005', '324790', null)
    union all
    select 'UK3247981' || lpad(cast(n as text), 5, '0'), 1, '03/202/0021', '324798', null
    from generate_series(1, 10) as n
    union all
    values ('UK324797100001', 1, '22/099/0099', '324797', null),
           ('UK324797100002', 1, '22/099/0099', '324797', null),
           ('UK324797100003', 1, '22/099/0099', '324797', null),
           ('UK324797100004', 1, '22/099/0099', '324797', null),
           ('UK324797100011', 2, '22/099/0099', '324797', 'Lost'),
           ('UK324797100012', 3, '22/099/0099', '324797', null),
           ('UK324797100013', 4, '22/099/0099', '324797', null)
),
removed as (
    delete from eartag.eartag
    where cph in (select cph from seed)
      and tag not in (select tag from seed)
)
insert into eartag.eartag (tag, status, cph, herd, order_type, order_date, status_reason, status_changed_by, reprint_count)
select tag, status, cph, herd, 1, '2026-01-01T09:00:00Z', status_reason, 'journey-tests-seed', 0
from seed
on conflict (tag) do update
    set status            = excluded.status,
        cph               = excluded.cph,
        herd              = excluded.herd,
        order_type        = excluded.order_type,
        order_date        = excluded.order_date,
        status_reason     = excluded.status_reason,
        status_changed_by = excluded.status_changed_by,
        reprint_count     = excluded.reprint_count;
