create table dirty_shipment(
   shipment_id text,
   origin_warehouse text,
   destination_city text,
   destination_state text,
   carrier text,
   ship_date date,
   delivery_date date,
   weight_kg numeric,
   freight_cost numeric,
   shipment_status text,
   items_count int ,
   damage_reported text
);

select * from dirty_shipment;

-- staging the dataset 
create table dirty_shipment_2 as
select * from dirty_shipment;

-- remove 
select * from dirty_shipment_2;

select * ,
row_number()over(partition by origin_warehouse,destination_city,destination_state,carrier, 
ship_date,delivery_date,weight_kg,freight_cost,shipment_status,items_count,damage_reported)
as row_num
from dirty_shipment_2
order by shipment_id;

with duplicate_cte as (
select * ,
row_number()over(partition by origin_warehouse,destination_city,destination_state,carrier, 
ship_date,delivery_date,weight_kg,freight_cost,shipment_status,items_count,damage_reported)
as row_num
from dirty_shipment_2
order by shipment_id
)
select * from duplicate_cte 
where row_num >1 ;

create table dirty_shipment_3(
   shipment_id text,
   origin_warehouse text,
   destination_city text,
   destination_state text,
   carrier text,
   ship_date date,
   delivery_date date,
   weight_kg numeric,
   freight_cost numeric,
   shipment_status text,
   items_count int ,
   damage_reported text,
   row_num int
);

insert into dirty_shipment_3
select * ,
row_number()over(partition by origin_warehouse,destination_city,destination_state,carrier, 
ship_date,delivery_date,weight_kg,freight_cost,shipment_status,items_count,damage_reported)
as row_num
from dirty_shipment_2
order by shipment_id;

select * from dirty_shipment_3;

select * from dirty_shipment_3
where row_num > 1;

delete from dirty_shipment_3 
where row_num > 1;

-- standardizing the dataset 
select * from dirty_shipment_3;

select origin_warehouse,trim(origin_warehouse)
from dirty_shipment_3;

update dirty_shipment_3 set origin_warehouse =trim(origin_warehouse);

update dirty_shipment_3 set origin_warehouse =initcap(trim(origin_warehouse));

select origin_warehouse from dirty_shipment_3;

-- destination_city
update dirty_shipment_3 set destination_city =trim(destination_city);

update dirty_shipment_3 set destination_city =initcap(trim(destination_city));

select destination_city from dirty_shipment_3;

--destination_state
update dirty_shipment_3 set destination_state =trim(destination_state);

update dirty_shipment_3 set destination_state =upper(trim(destination_state));

select destination_state from dirty_shipment_3;

--carrier
update dirty_shipment_3 set carrier =trim(carrier);

update dirty_shipment_3 set carrier =initcap(trim(carrier));

select carrier from dirty_shipment_3;

-- shipment_status
update dirty_shipment_3 set shipment_status =trim(shipment_status);

update dirty_shipment_3 set shipment_status =upper(trim(shipment_status));

select shipment_status from dirty_shipment_3;

-- damage_reported

update dirty_shipment_3 set damage_reported =trim(damage_reported);

update dirty_shipment_3 set damage_reported =upper(trim(damage_reported));

select damage_reported from dirty_shipment_3;

select destination_city, destination_state
from dirty_shipment_3;


-- removing and cleaning the null value
select destination_city,
case 
when destination_city is not null then destination_city
else 'Chicago'

end 
from dirty_shipment_3;

update dirty_shipment_3 set destination_city=
case 
when destination_city is not null then destination_city
else 'Chicago'

end 

select damage_reported,
case 
when damage_reported in ('YES','NO') then damage_reported
else 'UNKNOWN'
end 
from dirty_shipment_3;

update dirty_shipment_3 set damage_reported=
case 
when damage_reported in ('YES','NO') then damage_reported
else 'UNKNOWN'
end

select weight_kg,
case 
when weight_kg <0 then abs(weight_kg)
when weight_kg =0 then null
else weight_kg

end 
from dirty_shipment_3;

update dirty_shipment_3 set weight_kg =
case 
when weight_kg <0 then abs(weight_kg)
when weight_kg =0 then null
else weight_kg

end 

select * from dirty_shipment_3;

select items_count,
case 
when items_count <0 then abs(items_count)
when items_count =0 then null
else items_count

end 
from dirty_shipment_3;

update dirty_shipment_3 set items_count =
case 
when items_count <0 then abs(items_count)
when items_count =0 then null
else items_count

end 

update dirty_shipment_3 set ship_date='2024-01-15'
where shipment_id ='SHP-1005';

update dirty_shipment_3 set delivery_date='2024-02-26'
where shipment_id ='SHP-1019';

update dirty_shipment_3 set ship_date='2024-02-22'
where shipment_id ='SHP-1019';

select freight_cost,
case 
when freight_cost =0 then null
else freight_cost
end 
from dirty_shipment_3;

update dirty_shipment_3 set freight_cost=
case 
when freight_cost =0 then null
else freight_cost
end 

alter table dirty_shipment_3 
drop column row_num;

select shipment_id,max(weight_kg),min(weight_kg),avg(weight_kg),sum(weight_kg)
from dirty_shipment_3
group by shipment_id;

select destination_city,max(weight_kg),min(weight_kg),avg(weight_kg),sum(weight_kg)
from dirty_shipment_3
group by destination_city;

select destination_state,max(weight_kg),min(weight_kg),avg(weight_kg),sum(weight_kg)
from dirty_shipment_3
group by destination_state;

select carrier,max(weight_kg),min(weight_kg),avg(weight_kg),sum(weight_kg)
from dirty_shipment_3
group by carrier;

select min(ship_date),max(ship_date)
from dirty_shipment_3;

select min(delivery_date),max(delivery_date)
from dirty_shipment_3;

-- rolling sum 
SELECT 
    TO_CHAR(ship_date, 'YYYY-MM') AS months, 
    SUM(freight_cost) AS total_freight_cost
FROM dirty_shipment_3
WHERE ship_date IS NOT NULL
GROUP BY TO_CHAR(ship_date, 'YYYY-MM')
ORDER BY 1;

with rolling_total as (
SELECT 
    TO_CHAR(ship_date, 'YYYY-MM') AS months, 
    SUM(freight_cost) AS total_freight_cost
FROM dirty_shipment_3
WHERE ship_date IS NOT NULL
GROUP BY TO_CHAR(ship_date, 'YYYY-MM')
ORDER BY 1
)
select months,total_freight_cost,sum(total_freight_cost)
over(order by months)
as rolling_total
from rolling_total;


--ranking 

SELECT 
    destination_city,
    EXTRACT(YEAR FROM ship_date) AS shipment_year,
    SUM(weight_kg) AS total_weight
FROM dirty_shipment_3
WHERE ship_date IS NOT NULL
GROUP BY destination_city, EXTRACT(YEAR FROM ship_date)
ORDER BY 3;

with ship_month(destination_city,ship_date,weight_kg) as(
SELECT 
    destination_city,
    EXTRACT(YEAR FROM ship_date) AS shipment_year,
    SUM(weight_kg) AS total_weight
FROM dirty_shipment_3
WHERE ship_date IS NOT NULL
GROUP BY destination_city, EXTRACT(YEAR FROM ship_date)
),
ship_month_rank as(
select *, dense_rank()over(partition by ship_date order by weight_kg desc) as ranking 
from ship_month
WHERE ship_date IS NOT NULL
)
select * from ship_month_rank 
where ranking <=5;