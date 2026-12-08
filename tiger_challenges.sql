-- MLH Global Hack Week: Open Source Week - Tiger Cloud challenges
-- Service: ghw-tiger (Tiger Cloud, trial)

-- 1) First hypertable + 2) IoT sensor simulation (1000 rows)
create table conditions(time timestamptz not null, location text, temperature float);
select create_hypertable('conditions','time');
insert into conditions select now()-i*interval '1 min','office',20+sin(i/10.)*3 from generate_series(0,999)i;
select location, count(*), avg(temperature) from conditions group by location;

-- 3) Continuous aggregate for dashboards
create materialized view hourly with(timescaledb.continuous) as select time_bucket('1 hour',time) bucket, avg(temperature) avg_temp from conditions group by bucket with no data;
call refresh_continuous_aggregate('hourly', null, null);
select * from hourly order by bucket desc limit 5;

-- 4) Simulated real-time financial ticks (1000 rows)
create table stock_ticks(time timestamptz not null, symbol text, price float);
select create_hypertable('stock_ticks','time');
insert into stock_ticks select now()-i*interval '1 sec','SIM',100+sin(i/20.)*5 from generate_series(0,999)i;
select symbol, count(*), avg(price) from stock_ticks group by symbol;
