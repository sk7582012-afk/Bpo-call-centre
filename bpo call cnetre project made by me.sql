create table calls(Call_ID varchar(50) primary key,
Call_Date date,
Agent_ID varchar(50),
Customer_ID varchar(50),
Call_Type   varchar(50),
Channel  varchar(50),
Query_Type varchar(50),
Call_Duration numeric(10,2),
Wait_Time   numeric(10,2),
Call_Status varchar(50),
CSAT_Score int,
Shift  varchar(20),
FollowUp_Required varchar(20),
Sale_Converted  varchar(20),
Deal_Value  numeric(10,2) )


create table customers(Customer_ID varchar(50) primary key,
Customer_Name   varchar(50),
Gender varchar(20),
Age int,
City varchar(50),
State varchar(50),
Region varchar(20) )


create table Agents(Agent_ID varchar(50) primary key,
Agent_Name varchar(50),
Department varchar(50) )


--Q1.	Total	number	of	calls	handled	in	2024

select count(call_id)as total_call from calls
where to_char(call_date,'yyyy')='2024'


--Q2.	Count	of	calls	by	CallStatus

select call_status,count(*)as call_count from calls
group by call_status
order by call_count desc;

--Q3.	Average	CallDuration	by	QueryType

select query_type,round(avg(call_duration),2)as average_duration from calls
group by query_type
order by average_duration desc

--Q4.	Top	5	agents	by	total	number	of	calls	handled

select a.agent_name,count(c.call_id)as total_call_handel from calls c
join agents a
on c.agent_id=a.agent_id
group by a.agent_name
order by total_call_handel desc

--Q5.	Calls	with	WaitTime	greater	than	10	minutes

select count(call_id)as long_call from calls
where wait_time>'10';

--Q6.	Average	CSAT Score	per	Channel

select channel,round(avg(csat_score),2)as avg_csat from calls
group by channel

--Q7.	Departments	with	average	CSATScore	below	3.65

select a.department,round(avg(c.csat_score),2)as avg_csat from calls c
join agents a
on c.agent_id=a.agent_id
group by a.department
having avg(c.csat_score)<3.65

--Q8.	Region-wise	Resolved	call	percentage

select cu.region,
round(100*sum(case when c.call_status='Resolved' then 1 else 0 end)/count(*),2)as resolved_pct from calls c
join customers cu
on c.customer_id=cu.customer_id
group by cu.region

--Q9.	Top	10	agents	by	total	DealValue	(Sales	converted	calls)

select c.agent_id,a.agent_name,sum(c.deal_value)as sales_dealvalue from calls c
join agents a 
on c.agent_id=a.agent_id
group by a.agent_name,c.agent_id
order by sum(c.deal_value) desc limit 10


--Q10.	Monthly	call	volume	trend	for	2024

select to_char(call_date,'yyyy-mm')as months,count(call_id)as monthly_call_volume from calls
group by months
order by months 

--Q11.	Customers	with	more	than	10	total	calls	(frequent	callers)

select cu.customer_id,count(c.call_id)as total_calls, cu.customer_name from calls c
join customers cu
on
c.customer_id=cu.customer_id
group by cu.customer_id,cu.customer_name
having count(c.call_id)>10
order by count(c.call_id) desc

--Q12.	Escalation	rate	by	QueryType

select query_type,round(100 * sum(case when call_status='Escalated' then 1 else 0 end)/count(*),2)as
escalation_rate from calls group  by query_type
order by escalation_rate desc

--Q13.Rank agents	within	each	Department	by	total	calls	(window	function)

select a.agent_id,a.agent_name,a.department,count(c.call_id)as total_calls,
rank()over(partition by a.department order by count(c.call_id) desc)as rank from calls c
join agents a
on 
c.agent_id=a.agent_id
group by a.agent_id,a.agent_name,a.department

--Q14.	Running	total	of	daily	calls	in	January	2023	(window	function)

select call_date,count(call_id)as daily_calls,
sum(count(call_id))over(order by call_date)as runinig_total
from calls 
where to_char(call_date,'yyyy-mm')='2023-01'
group by call_date

---Q15.	Average	WaitTime	by	Shift	(CTE)
select shift,round(avg(wait_time),2)as average_wait_time from calls
group by shift
order by average_wait_time desc;

--Q16.	Top	5	states	by	number	of	escalated	calls

select cu.state,count(*)as total_esc_call from calls c
join customers cu
on 
c.customer_id=cu.customer_id
where c.call_status='Escalated'
group by cu.state
order by total_Esc_call desc limit 5

--Q17.	Top	10	agents	by	Sales	conversion	rate	(min.	100	sales	calls	handled)

select a.agent_id,a.agent_name,count(c.call_id)as sales_call,
sum(case when sale_converted='Yes' then 1 else 0 end )as sales_conversion,
round(100*sum(case when sale_converted='Yes' then 1 else 0 end)/count(c.call_id),2)as conversion_rate
from calls c 
join agents a 
on a.agent_id=c.agent_id
where c.query_type='Sales'
group by a.agent_id,a.agent_name
order by conversion_rate desc limit 

--Q18.	Follow-up	required	percentage	by	Department

SELECT	ag.Department,
round(100*sum(case when c.followup_required='Yes' then 1 else 0 end)/count(*),2) followup_pct
from calls c
join agents ag
on c.agent_id=ag.agent_id
group by ag.department

--Q19.Year-over-Year	DealValue	comparison	(2024	vs	2025)
select to_char(call_date,'yyyy')as years,sum(deal_value)as total_deal from calls
where to_char(call_date,'yyyy') in ('2024','2025')
group by years


--Q20.Average CSATScore	by	Agent (only	agents	handling	500+	calls)


select a.agent_name,a.agent_id,round(avg(c.csat_score),2)as average_csat,count(c.call_id)as total_call_handel from calls c 
join agents a on c.agent_id=a.agent_id
group by a.agent_name,a.agent_id
having count(c.call_id)>500
order by average_csat desc 































