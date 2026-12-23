-- Ear tag test data for the Cattle API database in the local lis-dev stack.
-- Local only: never run it against a shared environment.
-- Run it with `npm run seed:local-eartags` once lis-dev is up.
--
-- The register a cattle birth journey gets a holding's unallocated ear tags from the Cattle API
-- (register BFF -> GET /v1/holdings/{cph}/ear-tags?status=NEW), which reads eartag.eartag.
-- lis-dev starts with that table empty, so the calf ear tag lookup suggests nothing until this has run.
--
-- It first deletes every stored birth registration, as a birth that was sent changes two things other
-- tests rely on: its ear tag can't be registered again, and a birth CTS rejects is added to the
-- holding's cattle.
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
--   22/004/0004  no NEW ear tags     register.a.cattle.birth.no.ear.tags.feature (only searches)
--   22/003/0003  UK324788100001-099  register.a.cattle.birth.sending.feature, the only one that sends
-- Send births only from 22/003/0003, or through the Cattle API from 22/006/0006 (cattle.api.cts.status.feature)
-- and 22/007/0007 (cattle.api.cts.send.failure.feature): other tests count the other holdings' cattle.
--   22/002/0002  UK324787100001-099  register.a.cattle.birth.session.feature (sends nothing)
-- No holding is free for another birth feature: it would need a new one in lis-fake-service.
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
--   UK324537500001, UK999999500001, UK888888500001  NEW, the same last 6 digits under three herd
--                       marks, as a holding with tags from more than one herd has
--   UK3245377000001     NEW, 15 characters: the longest an ear tag may be
--   NL123456789, BE12345678, ES1234567890123  NEW (EU imports of other lengths)
--   UK324537600001-2000 NEW, a large stock, as a big farm's order might be
--                       (all of these are in register.a.cattle.birth.feature)
-- Holdings 22/002/0002 to 22/007/0007 (the multiple holdings user, Fairfield Farmer, CUST0002 in
-- lis-fake-service). Each has one cow to be the dam (22/003 has two). Tags use each holding's herd mark:
--   22/002/0002  UK324787100001-099  NEW (register.a.cattle.birth.session.feature, dam UK200000000013)
--   22/003/0003  UK324788100001-099  NEW (register.a.cattle.birth.sending.feature, dams UK200000000014
--                                    and UK200000000021)
--                UK324788190001      NEW, but left out of the fake CTS's list, so CTS rejects it as
--                                    not issued (the list is in lis-fake-service,
--                                    data/fixtures/cts-unused-ear-tags.json)
--                UK200000000013      NEW, though a live animal (on 22/002/0002) has it, so it's
--                                    rejected as already used
--   22/004/0004  UK324789100001-099  USED: a holding with no NEW ear tags left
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

-- cascade also empties what refers to a submission: cattle.animal (and its errors, identities,
-- relationships and status history), intake.submission_animal(_error) and movement.movement.
-- cts.request is linked by submission reference rather than a foreign key, so it is named too
truncate intake.submission, cts.request cascade;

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
           ('UK324537200012', 1, '22/001/0001', '324537', null),
           ('UK324537500001', 1, '22/001/0001', '324537', null),
           ('UK999999500001', 1, '22/001/0001', '999999', null),
           ('UK888888500001', 1, '22/001/0001', '888888', null),
           ('UK3245377000001', 1, '22/001/0001', '324537', null),
           ('NL123456789', 1, '22/001/0001', null, null),
           ('BE12345678', 1, '22/001/0001', null, null),
           ('ES1234567890123', 1, '22/001/0001', null, null)
    union all
    select 'UK3245376' || lpad(cast(n as text), 5, '0'), 1, '22/001/0001', '324537', null
    from generate_series(1, 2000) as n
    union all
    select 'UK' || holding.herd || '1' || lpad(cast(n as text), 5, '0'), holding.status, holding.cph, holding.herd, null
    from (values ('22/002/0002', '324787', 1),
                 ('22/003/0003', '324788', 1),
                 ('22/004/0004', '324789', 3),
                 ('22/005/0005', '324790', 1),
                 ('22/006/0006', '324791', 1),
                 ('22/007/0007', '324792', 1)) as holding (cph, herd, status)
         cross join generate_series(1, 99) as n
    union all
    values ('UK324790190001', 2, '22/005/0005', '324790', 'Lost'),
           ('UK324790190002', 3, '22/005/0005', '324790', null),
           ('UK324790190003', 4, '22/005/0005', '324790', null),
           ('UK324788190001', 1, '22/003/0003', '324788', null),
           ('UK200000000013', 1, '22/003/0003', '200000', null)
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

-- Ear tags with unusual values in each column, to see what the birth journey makes of them.
-- The Cattle API's ear tag list sends only the tag and its status, so the other columns only
-- matter if they stop a NEW tag being offered. The statement above deletes these first (they
-- aren't in its list), and this one puts them back, so they too are reset on every run.
--   22/001/0001, NEW, one unusual value each (register.a.cattle.birth.feature):
--     UK324537300001  herd null             UK324537300007  order type 5 Slaughter
--     UK324537300002  herd 999999 (not the  UK324537300008  order date null
--                     holding's herd mark)  UK324537300009  order date in 2099
--     UK324537300003  status reason Lost    UK324537300010  status changed by null
--     UK324537300004  order type 2 EID      UK324537300011  reprint count 5
--     UK324537300005  order type 3 Reinstatement
--     UK324537300006  order type 4 Replica
--   22/001/0001, NEW, the tag not stored the usual way (register.a.cattle.birth.feature):
--     'uk324537400001' lower case, 'UK 324537 400002' spaces, ' UK324537400003 ' spaces either end
--   22/005/0005, NEW, a 16 character tag, one over the limit (register.a.cattle.birth.validation.feature):
--     'UK32479040000100'
-- The cph can't be unusual: the table only accepts the 00/000/0000 format
insert into eartag.eartag (tag, status, cph, herd, order_type, order_date, status_reason, status_changed_by, reprint_count)
values ('UK324537300001', 1, '22/001/0001', null, 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300002', 1, '22/001/0001', '999999', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300003', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', 'Lost', 'journey-tests-seed', 0),
       ('UK324537300004', 1, '22/001/0001', '324537', 2, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300005', 1, '22/001/0001', '324537', 3, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300006', 1, '22/001/0001', '324537', 4, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300007', 1, '22/001/0001', '324537', 5, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300008', 1, '22/001/0001', '324537', 1, null, null, 'journey-tests-seed', 0),
       ('UK324537300009', 1, '22/001/0001', '324537', 1, '2099-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK324537300010', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', null, null, 0),
       ('UK324537300011', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 5),
       ('uk324537400001', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK 324537 400002', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       (' UK324537400003 ', 1, '22/001/0001', '324537', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0),
       ('UK32479040000100', 1, '22/005/0005', '324790', 1, '2026-01-01T09:00:00Z', null, 'journey-tests-seed', 0)
on conflict (tag) do update
    set status            = excluded.status,
        cph               = excluded.cph,
        herd              = excluded.herd,
        order_type        = excluded.order_type,
        order_date        = excluded.order_date,
        status_reason     = excluded.status_reason,
        status_changed_by = excluded.status_changed_by,
        reprint_count     = excluded.reprint_count;

-- The truncate at the top also deleted lis-dev's reference cattle (the lis-fake-service animals,
-- such as UK200000000001 and the cattle on 22/001/0001), which the Cattle API reads from its own
-- tables since 0.64.0. lis-dev's seed service leaves this function in the database to put them
-- back. It runs last so their ear tag identities link to the tags seeded above.
select lis_dev.seed_reference_cattle();
