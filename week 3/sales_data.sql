SELECT *
FROM analyst.sales;
-- has 2823 rows and 25 columns
------------------------------------- fill missing values
UPDATE analyst.sales
SET
    "ADDRESSLINE2" = COALESCE("ADDRESSLINE2", 'Unknown'),
    "STATE" = COALESCE("STATE", 'Unknown'),
    "TERRITORY" = COALESCE("TERRITORY", 'Unknown')
	"POSTALCODE"= COALESCE("POSTALCODE",'Unknown')
WHERE "ADDRESSLINE2" IS NULL 
   OR "STATE" IS NULL 
   OR "TERRITORY" IS NULL;

------------------------------------- format the headers into lowercase
DO $$ 
DECLARE 
    r RECORD;
BEGIN 
    FOR r IN 
        SELECT column_name 
        FROM information_schema.columns 
        WHERE table_schema = 'analyst' 
          AND table_name = 'sales'
    LOOP
        EXECUTE format('ALTER TABLE analyst.sales RENAME COLUMN %I TO %I', 
                       r.column_name, lower(r.column_name));
    END LOOP;
END $$;

-------------------------------------
SELECT DISTINCT(productline)
FROM analyst.sales;
/*  
"Classic Cars"
"Trains"
"Planes"
"Trucks and Buses"
"Vintage Cars"
"Motorcycles"
"Ships" */
---------------------------------------
SELECT DISTINCT(status)
FROM analyst.sales;
/*
Shipped
"Resolved"
"Disputed"
"Cancelled"
"In Process"
"On Hold" */
----------------------------------------
SELECT DISTINCT(country)
FROM analyst.sales;
/*
"Spain"
"Switzerland"
"Italy"
"Belgium"
"Sweden"
"Norway"
"France"
"USA"
"Austria"
"UK"
"Australia"
"Ireland"
"Germany"
"Japan"
"Denmark"
"Singapore"
"Canada"
"Philippines"
"Finland" */
--------------------------------------
SELECT DISTINCT(customername)
FROM analyst.sales;
/*
"Mini Gifts Distributors Ltd."
"Auto Canal Petit"
"Muscle Machine Inc"
"Anna's Decorations, Ltd"
"Super Scale Inc."
"Microscale Inc."
"L'ordine Souveniers"
"Euro Shopping Channel"
"Signal Collectibles Ltd."
"Quebec Home Shopping Network"
"Online Mini Collectables"
"Australian Collectables, Ltd"
"Bavarian Collectables Imports, Co."
"Oulu Toy Supplies, Inc."
"Marseille Mini Autos"
"Double Decker Gift Stores, Ltd"
"CAF Imports"
"Atelier graphique"
"Men 'R' US Retailers, Ltd."
"Danish Wholesale Imports"
"The Sharp Gifts Warehouse"
"Amica Models & Co."
"Scandinavian Gift Ideas"
"Technics Stores Inc."
"Heintze Collectables"
"Vida Sport, Ltd"
"Tekni Collectables Inc."
"Signal Gift Stores"
"Toms Spezialitten, Ltd"
"Classic Legends Inc."
"Alpha Cognac"
"Motor Mint Distributors Inc."
"Auto Assoc. & Cie."
"Marta's Replicas Co."
"Handji Gifts& Co"
"Suominen Souveniers"
"Clover Collections, Co."
"Royale Belge"
"Norway Gifts By Mail, Co."
"Diecast Collectables"
"Vitachrome Inc."
"Mini Auto Werke"
"FunGiftIdeas.com"
"Dragon Souveniers, Ltd."
"Daedalus Designs Imports"
"Australian Gift Network, Co"
"Volvo Model Replicas, Co"
"Saveley & Henriot, Co."
"Osaka Souveniers Co."
"West Coast Collectables Co."
"AV Stores, Co."
"Salzburg Collectables"
"Mini Wheels Co."
"Tokyo Collectables, Ltd"
"Reims Collectables"
"Auto-Moto Classics Inc."
"Land of Toys Inc."
"Mini Creations Ltd."
"Diecast Classics Inc."
"Toys4GrownUps.com"
"Collectables For Less Inc."
"Corrida Auto Replicas, Ltd"
"Petit Auto"
"Classic Gift Ideas, Inc"
"Collectable Mini Designs Co."
"Stylish Desk Decors, Co."
"Cambridge Collectables Co."
"Mini Caravy"
"Boards & Toys Co."
"giftsbymail.co.uk"
"Cruz & Sons Co."
"Gifts4AllAges.com"
"Herkku Gifts"
"Toys of Finland, Co."
"Rovelli Gifts"
"Australian Collectors, Co."
"Mini Classics"
"Lyon Souveniers"
"Iberia Gift Imports, Corp."
"Blauer See Auto, Co."
"La Corne D'abondance, Co."
"La Rochelle Gifts"
"Souveniers And Things Co."
"Royal Canadian Collectables, Ltd."
"Canadian Gift Exchange Network"
"UK Collectables, Ltd."
"Online Diecast Creations Co."
"Corporate Gift Ideas Co."
"Enaco Distributors"
"Baane Mini Imports"
"Gift Depot Inc."
"Gift Ideas Corp." */
--------------------------------------------------- create total price for each order made and store it in a col
ALTER TABLE analyst.sales
ADD COLUMN totalprice NUMERIC;

UPDATE analyst.sales
SET totalprice= quantityordered * priceeach;
--------------------------------------------------- create taxes/fees charged in each order and store it in a col
ALTER TABLE analyst.sales
ADD COLUMN taxesfee NUMERIC;

UPDATE analyst.sales
SET taxesfee= sales - totalprice;
------------------------------------------------- Total Shipment status of orders
SELECT
    status,
    COUNT(*) AS total
FROM analyst.sales
GROUP BY status
ORDER BY total DESC;
/*
"status"	"total"
"Shipped"	2617
"Cancelled"	60
"Resolved"	47
"On Hold"	44
"In Process"	41
"Disputed"	14
*/
-------------------------------------------------- Total Quantity of each product successfully shipped
SELECT productline,SUM(quantityordered) AS  total
FROM analyst.sales
WHERE status = 'Shipped'
GROUP BY productline
ORDER BY total DESC;

/*"productline"	"total"
"Classic Cars"	31955
"Vintage Cars"	19281
"Motorcycles"	11355
"Trucks and Buses"	10009
"Planes"	9389
"Ships"	6792
"Trains"	2622 */
--------------------------------------------single best-selling product line for each year(quantity)
WITH ranked_sales AS (
    SELECT 
        year_id,
        productline,
        SUM(quantityordered) AS total_quantity,
        DENSE_RANK() OVER(PARTITION BY year_id ORDER BY SUM(quantityordered) DESC) as rank
    FROM analyst.sales
    WHERE status = 'Shipped'
    GROUP BY year_id, productline
)
SELECT 
    year_id, 
    productline, 
    total_quantity
FROM ranked_sales
WHERE rank = 1
ORDER BY year_id ASC;
/*
2003	"Classic Cars"	12369
2004	"Classic Cars"	14923
2005	"Classic Cars"	4663 */
--------------------------------------------------single best-selling product line for each year(revenue)
WITH revenue AS (
  SELECT year_id,productline,SUM(sales) AS total,
  DENSE_RANK() OVER (
					PARTITION BY year_id 
					ORDER BY SUM(sales) DESC
  ) AS rank
  FROM analyst.sales
  WHERE status= 'Shipped'
  GROUP BY year_id,productline,sales
)

SELECT year_id,productline,total
FROM revenue
WHERE rank=1;
/*
"year_id"	"productline"	"total"
2003	"Classic Cars"	14762.32
2004	"Vintage Cars"	12536.5
2005	"Classic Cars"	11887.8     */
---------------------------------------Gross revneue per month(top 5) from 2003 to 2005 
SELECT month_id,SUM(sales) AS total
FROM analyst.sales
WHERE status ='Shipped'
GROUP BY month_id
ORDER BY total DESC ;
/*
"month_id"	"total"
11	2068546.8499999996
10	1043953.7100000001
2	810441.9
1	741601.0800000007
3	700685.6700000004
*/
----------------------------------------------Top 5 countries selling products successfully(revenue)
SELECT country,SUM(sales) AS total
FROM analyst.sales
WHERE status = 'Shipped'
GROUP BY country
ORDER BY total DESC;

/*
"country"	"total"
"USA"	3372204.2800000003
"France"	1067131.8299999996
"Spain"	1044905.31
"Australia"	572273.58
"UK"	428472.21
*/
----------------------------------------------Top 5 countries selling products successfully(quantity)
SELECT country,SUM(quantityordered) AS total
FROM analyst.sales
WHERE status = 'Shipped'
GROUP BY country
ORDER BY total DESC;

/*
"country"	"total"
"USA"	32923
"France"	10663
"Spain"	10646
"Australia"	5550
"UK"	4584
*/
-----------------------------------------------Top 5 selling products per country(revenue)
WITH con AS (
	SELECT country,productline,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country 
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status='Shipped'
	GROUP BY country,productline
)

SELECT country,productline,total
FROM con
WHERE rank=1
ORDER BY total DESC;
/*
"country"	"productline"	"total"
"USA"	"Classic Cars"	1279687.8399999992
"Spain"	"Classic Cars"	460441.8299999998
"France"	"Classic Cars"	370339.5200000001
"Australia"	"Classic Cars"	169659.88000000006
"Finland"	"Classic Cars"	153552.24000000002
*/
------------------------------------------------Top 5 selling products per country and its city(revenue)
WITH con AS (
	SELECT country,city,productline,state,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country 
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status='Shipped'
	GROUP BY country,city,productline,state
)

SELECT country,city,productline,total
FROM con
WHERE rank=1
ORDER BY total DESC;

/*
"country"	"city"	"productline"	"total"
"Spain"	"Madrid"	"Classic Cars"	434330.97999999975
"USA"	"San Rafael"	"Classic Cars"	282079.44
"Singapore"	"Singapore"	"Classic Cars"	132890.44
"Switzerland"	"Gensve"	"Classic Cars"	117713.55999999998
"France"	"Paris"	"Classic Cars"	108026.21999999999
*/
--------------------------------------------------Top 5 selling products per country,city and state(revenue)
WITH con AS (
	SELECT country,city,productline,state,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country 
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status='Shipped'
		AND state != 'Unknown'
	GROUP BY country,city,productline,state
)

SELECT country,city,productline,state,total
FROM con
WHERE rank=1
ORDER BY total DESC;
/*
"country"	"city"	"productline"	"state"	"total"
"USA"	"San Rafael"	"Classic Cars"	"CA"	282079.44
"Australia"	"North Sydney"	"Classic Cars"	"NSW"	74492.23999999999
"Canada"	"Vancouver"	"Trucks and Buses"	"BC"	32493.219999999998
"Japan"	"Minato-ku"	"Classic Cars"	"Tokyo"	30157.06
"UK"	"Cowes"	"Ships"	"Isle of Wight"	26399.489999999998
*/

-------------------------------------Top 5 companies with successfull products sold(quantity)
SELECT customername,SUM(quantityordered) AS total
FROM analyst.sales
WHERE status = 'Shipped'
GROUP BY customername
ORDER BY total DESC;
/*
"customername"	"total"
"Euro Shopping Channel"	7544
"Mini Gifts Distributors Ltd."	6291
"Australian Collectors, Co."	1926
"AV Stores, Co."	1778
"Muscle Machine Inc"	1775
*/
---------------------------------------------Top 5 companies with successfull products sold(revenue)
SELECT customername,SUM(sales) AS total
FROM analyst.sales
WHERE status = 'Shipped'
GROUP BY customername
ORDER BY total DESC;
/*
"customername"	"total"
"Euro Shopping Channel"	741512.5000000002
"Mini Gifts Distributors Ltd."	647596.3099999999
"Australian Collectors, Co."	200995.40999999995
"Muscle Machine Inc"	197736.93999999997
"Dragon Souveniers, Ltd."	172989.68000000008
*/
------------------------------- Top 5 companies with successfull products sold per country(revenue)
WITH customer AS (
	SELECT customername,country,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY customername,country
	ORDER BY total DESC
)

SELECT customername,country,total
FROM customer
WHERE rank=1;

/*
"customername"	"country"	"total"
"Euro Shopping Channel"	"Spain"	741512.5000000002
"Mini Gifts Distributors Ltd."	"USA"	647596.3099999999
"Australian Collectors, Co."	"Australia"	200995.40999999995
"Dragon Souveniers, Ltd."	"Singapore"	172989.68000000008
"AV Stores, Co."	"UK"	157807.80999999997
*/
-------------------------------- Top 5 companies with successfull products sold per country and state(revenue)
WITH customer AS (
	SELECT customername,country,state,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
		AND state != 'Unknown'
	GROUP BY customername,country,state
	ORDER BY total DESC
)

SELECT customername,country,state,total
FROM customer
WHERE rank=1;
----------------------- Top 5 companies with successfull products(productline) sold per country and state(revenue)
WITH customer AS (
	SELECT customername,country,productline,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY country
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY customername,country,productline
	ORDER BY total DESC
)

SELECT customername,country,productline,total
FROM customer
WHERE rank=1;
/*
"customername"	"country"	"productline"	"total"
"Euro Shopping Channel"	"Spain"	"Classic Cars"	393760.9199999998
"Mini Gifts Distributors Ltd."	"USA"	"Classic Cars"	282079.44
"Vida Sport, Ltd"	"Switzerland"	"Classic Cars"	117713.55999999998
"L'ordine Souveniers"	"Italy"	"Classic Cars"	94119.78
"Toms Spezialitten, Ltd"	"Germany"	"Classic Cars"	92809.08
*/
-------------- Best customers per year,country,product and sum of sales
WITH customer AS (
	SELECT year_id,customername,country,productline,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY year_id
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY year_id,customername,country,productline
	ORDER BY total DESC
)

SELECT year_id,customername,country,productline,total
FROM customer
WHERE rank=1;
/*
"year_id"	"customername"	"country"	"productline"	"total"
2004	"Euro Shopping Channel"	"Spain"	"Classic Cars"	184272.20000000007
2005	"Euro Shopping Channel"	"Spain"	"Classic Cars"	121109.93000000001
2003	"Muscle Machine Inc"	"USA"	"Classic Cars"	95656.62000000001
*/
-------------- Best customers per year,country,product,deal size and sum of sales
WITH customer AS (
	SELECT year_id,customername,country,productline,dealsize,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY year_id
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY year_id,customername,country,productline,dealsize
	ORDER BY total DESC
)

SELECT year_id,customername,country,productline,total,dealsize
FROM customer
WHERE rank=1;
/*
"year_id"	"customername"	"country"	"productline"	"total"	"dealsize"
2004	"Euro Shopping Channel"	"Spain"	"Classic Cars"	120499.76	"Medium"
2005	"Euro Shopping Channel"	"Spain"	"Classic Cars"	86900.37999999999	"Medium"
2003	"Euro Shopping Channel"	"Spain"	"Classic Cars"	58366.97	"Medium"
*/
----------------- Maximum Sales Revenue per Calendar Month with country,company and product type
WITH customer AS (
	SELECT year_id,month_id,customername,country,productline,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY month_id
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY year_id,month_id,customername,country,productline
	ORDER BY total DESC
)

SELECT month_id,year_id,customername,country,productline,total
FROM customer
WHERE rank=1;
/*
"month_id"	"year_id"	"customername"	"country"	"productline"	"total"
2	2005	"Euro Shopping Channel"	"Spain"	"Classic Cars"	77783.56
8	2004	"Vida Sport, Ltd"	"Switzerland"	"Classic Cars"	67281.01000000001
1	2004	"Euro Shopping Channel"	"Spain"	"Classic Cars"	65165.17
10	2004	"Toms Spezialitten, Ltd"	"Germany"	"Classic Cars"	64573.72
11	2003	"Online Diecast Creations Co."	"USA"	"Classic Cars"	63981.44999999999
5	2005	"Salzburg Collectables"	"Austria"	"Classic Cars"	59475.100000000006
7	2004	"L'ordine Souveniers"	"Italy"	"Classic Cars"	56421.65000000001
12	2003	"Muscle Machine Inc"	"USA"	"Classic Cars"	49798.07000000001
3	2005	"Mini Gifts Distributors Ltd."	"USA"	"Classic Cars"	47261.27
6	2003	"Muscle Machine Inc"	"USA"	"Classic Cars"	45858.55000000001
9	2003	"Anna's Decorations, Ltd"	"Australia"	"Classic Cars"	43593.54000000001
4	2005	"UK Collectables, Ltd."	"UK"	"Motorcycles"	40802.810000000005
*/
-------------------- Maximum Sales Revenue per Calendar Month with country,company,producttype and product size
WITH customer AS (
	SELECT year_id,month_id,customername,country,productline,dealsize,SUM(sales) AS total,
	DENSE_RANK() OVER (
				PARTITION BY month_id
				ORDER BY SUM(sales) DESC
	) AS rank
	FROM analyst.sales
	WHERE status = 'Shipped'
	GROUP BY year_id,month_id,customername,country,productline,dealsize
	ORDER BY total DESC
)

SELECT month_id,year_id,customername,country,productline,total,dealsize
FROM customer
WHERE rank=1;

/*
"month_id"	"year_id"	"customername"	"country"	"productline"	"total"	"dealsize"
2	2005	"Euro Shopping Channel"	"Spain"	"Classic Cars"	60996.899999999994	"Medium"
8	2004	"Vida Sport, Ltd"	"Switzerland"	"Classic Cars"	58972.450000000004	"Medium"
1	2004	"Euro Shopping Channel"	"Spain"	"Classic Cars"	57799.5	"Medium"
11	2003	"Online Diecast Creations Co."	"USA"	"Classic Cars"	48200.46	"Medium"
12	2003	"Muscle Machine Inc"	"USA"	"Classic Cars"	46307.22	"Medium"
10	2004	"Toms Spezialitten, Ltd"	"Germany"	"Classic Cars"	45577.59	"Medium"
3	2003	"Cruz & Sons Co."	"Philippines"	"Classic Cars"	36806.66	"Medium"
5	2005	"Salzburg Collectables"	"Austria"	"Classic Cars"	35949.67	"Medium"
6	2003	"Muscle Machine Inc"	"USA"	"Classic Cars"	33931.3	"Large"
9	2003	"Anna's Decorations, Ltd"	"Australia"	"Classic Cars"	30528.98	"Medium"
7	2003	"Mini Gifts Distributors Ltd."	"USA"	"Classic Cars"	29822.510000000002	"Medium"
4	2005	"Mini Caravy"	"France"	"Classic Cars"	29076.91	"Large"
*/

----CUSTOMER BEHAVIOR-----------
ALTER TABLE analyst.sales
ADD COLUMN fullnames TEXT;

UPDATE analyst.sales
SET fullnames = contactfirstname || ' ' || contactlastname;

-----Top 5 customers with highest transactions/orders from different countries
SELECT fullnames,country,COUNT(quantityordered) AS total
FROM analyst.sales
WHERE status ='Shipped'
GROUP BY fullnames,country
ORDER BY total DESC;
/*
"fullnames"	"country"	"total"
"Diego Freyre"	"Spain"	213
"Valarie Nelson"	"USA"	178
"Peter Ferguson"	"Australia"	55
"Victoria Ashworth"	"UK"	51
"Giovanni Rovelli"	"Italy"	48
"Jeff Young"	"USA"	48
*/ 
----------Top 5 customers with highest quantities bought from different countries
SELECT fullnames,country,SUM(quantityordered) AS total
FROM analyst.sales
WHERE status ='Shipped'
GROUP BY fullnames,country
ORDER BY total DESC;
/*
"fullnames"	"country"	"total"
"Diego Freyre"	"Spain"	7544
"Valarie Nelson"	"USA"	6291
"Peter Ferguson"	"Australia"	1926
"Victoria Ashworth"	"UK"	1778
"Jeff Young"	"USA"	1775
*/
---------Top 5 customers with successful orders from different countries with phone and product type 
WITH contact AS(
	SELECT fullnames,phone,productline,country,COUNT(quantityordered) AS total,
	DENSE_RANK() OVER (
			PARTITION BY phone
			ORDER BY COUNT(quantityordered) DESC
			) AS rank
	FROM analyst.sales
	WHERE status='Shipped'
	GROUP BY fullnames,phone,productline,country
	ORDER BY total DESC
	)

SELECT fullnames,phone,productline,country,total
FROM contact
WHERE rank=1;
/*
"fullnames"	"phone"	"productline"	"country"	"total"
"Diego Freyre"	"(91) 555 94 44"	"Classic Cars"	"Spain"	104
"Valarie Nelson"	"4155551450"	"Classic Cars"	"USA"	67
"Jeff Young"	"2125557413"	"Classic Cars"	"USA"	34
"Michael Holz"	"0897-034555"	"Classic Cars"	"Switzerland"	31
"Anna O'Hara"	"02 9936 8555"	"Classic Cars"	"Australia"	24
*/
---------Top 5 customers with total revenue gained from different countries with phone and product type 
WITH contact AS(
	SELECT fullnames,phone,productline,country,year_id,SUM(sales) AS total,
	DENSE_RANK() OVER (
			PARTITION BY phone
			ORDER BY COUNT(quantityordered) DESC
			) AS rank
	FROM analyst.sales
	WHERE status='Shipped'
	GROUP BY fullnames,phone,productline,country,year_id
	ORDER BY total DESC
	)

SELECT fullnames,phone,productline,country,year_id,total
FROM contact
WHERE rank=1;
/*
"fullnames"	"phone"	"productline"	"country"	"year_id"	"total"
"Diego Freyre"	"(91) 555 94 44"	"Classic Cars"	"Spain"	2004	184272.20000000007
"Michael Holz"	"0897-034555"	"Classic Cars"	"Switzerland"	2004	117713.55999999998
"Valarie Nelson"	"4155551450"	"Classic Cars"	"USA"	2005	96298.41000000002
"Jeff Young"	"2125557413"	"Classic Cars"	"USA"	2003	95656.62000000001
"Eric Natividad"	"+65 221 7555"	"Classic Cars"	"Singapore"	2003	78090.03
*/

------- Total Fees Received is 1741742.059999999999538
SELECT SUM(taxesfee) AS total
FROM analyst.sales;
------- Total Revenue Received per productline
SELECT productline,SUM(sales) AS total
FROM analyst.sales
WHERE taxesfee != 0
	AND status= 'Shipped'
GROUP BY productline 
ORDER BY total DESC;

/*
"productline"	"total"
"Classic Cars"	2843180.9300000006
"Vintage Cars"	940928.9799999999
"Trucks and Buses"	783942.1200000002
"Motorcycles"	676490.0200000007
"Planes"	388707.9199999999
"Ships"	208563.44000000003
"Trains"	88448.31000000001
*/

------- Total fees made per productline
SELECT productline,SUM(taxesfee) AS total
FROM analyst.sales
WHERE taxesfee != 0
	AND status ='Shipped'
GROUP BY productline
ORDER BY total DESC;

/*
"productline"	"total"
"Classic Cars"	906980.9299999999996
"Vintage Cars"	238028.98000000000095
"Motorcycles"	187890.019999999999518
"Trucks and Buses"	166142.12000000000017
"Planes"	93307.9199999999995
"Ships"	27463.4400000000004
"Trains"	20548.31
*/
------------ Top 5 countries charged with fees and their own product
WITH car AS (
	SELECT productline,country,SUM(taxesfee) AS total,
	DENSE_RANK() OVER(
			PARTITION BY country
			ORDER BY SUM(taxesfee)
	) AS rank
	FROM analyst.sales
	WHERE taxesfee != 0
		AND status='Shipped'
	GROUP BY productline,country
	ORDER BY total DESC
	)

SELECT productline,country,total
FROM car
WHERE rank=1;
/*
"productline"	"country"	"total"
"Classic Cars"	"Switzerland"	24368.65
"Planes"	"Australia"	5166.6799999999999
"Ships"	"France"	3156.28
"Trucks and Buses"	"UK"	2862.59
"Planes"	"Norway"	2492.7299999999998
*/


-------Total number of orders per product charged with no fee
SELECT productline,COUNT(productline) AS total
FROM analyst.sales
WHERE taxesfee = 0
	AND status ='Shipped'
GROUP BY productline
ORDER BY total DESC;
/*
"productline"	"total"
"Classic Cars"	363
"Vintage Cars"	354
"Planes"	187
"Motorcycles"	183
"Ships"	142
"Trucks and Buses"	110
"Trains"	55
*/
----Top 5 countries charged with no fees and their own product and total revenue
WITH car AS (
	SELECT productline,country,SUM(sales) AS total,
	DENSE_RANK() OVER(
			PARTITION BY country
			ORDER BY SUM(sales)
	) AS rank
	FROM analyst.sales
	WHERE taxesfee = 0
		AND status='Shipped'
	GROUP BY productline,country
	ORDER BY total DESC
	)

SELECT productline,country,total
FROM car
WHERE rank=1;
/*
"productline"	"country"	"total"
"Trains"	"USA"	48326.22
"Classic Cars"	"Switzerland"	33744.909999999996
"Trains"	"Spain"	21224.719999999998
"Motorcycles"	"UK"	7355.910000000001
"Trains"	"France"	6217.56
*/

