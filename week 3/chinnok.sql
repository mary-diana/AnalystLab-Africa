--CREATE CONSTRAINTS
ALTER TABLE chinook.album
ADD CONSTRAINT album_pkey PRIMARY KEY (albumid)

ALTER TABLE chinook.artist
ADD CONSTRAINT artist_pkey PRIMARY KEY (artistid)

ALTER TABLE chinook.customer
ADD CONSTRAINT customer_pkey PRIMARY KEY  (customerid)

ALTER TABLE chinook.employee
ADD CONSTRAINT employee_pkey PRIMARY KEY  (employeeid)

ALTER TABLE chinook.genre
ADD CONSTRAINT genre_pkey PRIMARY KEY (genreid)

ALTER TABLE chinook.invoice
ADD CONSTRAINT invoice_pkey PRIMARY KEY  (invoiceid)

ALTER TABLE chinook.invoiceline
ADD  CONSTRAINT invoice_line_pkey PRIMARY KEY  (invoicelineid)

ALTER TABLE chinook.mediatype
ADD CONSTRAINT media_type_pkey PRIMARY KEY  (mediatypeid)

ALTER TABLE chinook.playlist
ADD CONSTRAINT playlist_pkey PRIMARY KEY  (playlistid)

ALTER TABLE chinook.playlisttrack
ADD CONSTRAINT playlist_track_pkey PRIMARY KEY  (playlistid, trackid)

ALTER TABLE chinook.track
ADD CONSTRAINT track_pkey PRIMARY KEY  (trackid)

--CREATE RELATIONSHIPS AND Primary Key INDEXES
ALTER TABLE chinook.album ADD CONSTRAINT album_artist_id_fkey
    FOREIGN KEY (artistid) REFERENCES chinook.artist (artistid)
	CREATE INDEX album_artist_id_idx ON chinook.album (artistid);

ALTER TABLE chinook.customer ADD CONSTRAINT customer_support_rep_id_fkey
    FOREIGN KEY (supportrepid) REFERENCES chinook.employee (employeeid)
	CREATE INDEX customer_support_rep_id_idx ON chinook.customer (supportrepid);

ALTER TABLE chinook.employee ADD CONSTRAINT employee_reports_to_fkey
    FOREIGN KEY (reportsto) REFERENCES chinook.employee (employeeid) 
	CREATE INDEX employee_reports_to_idx ON chinook.employee (reportsto);

ALTER TABLE chinook.invoice ADD CONSTRAINT invoice_customer_id_fkey
    FOREIGN KEY (customerid) REFERENCES chinook.customer (customerid) 
	CREATE INDEX invoice_customer_id_idx ON chinook.invoice (customerid);

ALTER TABLE chinook.invoiceline ADD CONSTRAINT invoice_line_invoice_id_fkey
    FOREIGN KEY (invoiceid) REFERENCES chinook.invoice (invoiceid) 
	CREATE INDEX invoice_line_invoice_id_idx ON chinook.invoiceline (invoiceid);

ALTER TABLE chinook.invoiceline ADD CONSTRAINT invoice_line_track_id_fkey
    FOREIGN KEY (trackid) REFERENCES chinook.track (trackid) 
	CREATE INDEX invoice_line_track_id_idx ON chinook.invoiceline (trackid);

ALTER TABLE chinook.playlisttrack ADD CONSTRAINT playlist_track_playlist_id_fkey
    FOREIGN KEY (playlistid) REFERENCES chinook.playlist (playlistid)
	CREATE INDEX playlist_track_playlist_id_idx ON chinook.playlisttrack (playlistid);

ALTER TABLE chinook.playlisttrack ADD CONSTRAINT playlist_track_track_id_fkey
    FOREIGN KEY (trackid) REFERENCES chinook.track (trackid)
	CREATE INDEX playlist_track_track_id_idx ON chinook.playlisttrack (trackid);

ALTER TABLE chinook.track ADD CONSTRAINT track_album_id_fkey
    FOREIGN KEY (albumid) REFERENCES chinook.album (albumid) 
	CREATE INDEX track_album_id_idx ON chinook.track (albumid);

ALTER TABLE chinook.track ADD CONSTRAINT track_genre_id_fkey
    FOREIGN KEY (genreid) REFERENCES chinook.genre (genreid)
	CREATE INDEX track_genre_id_idx ON chinook.track (genreid);

ALTER TABLE chinook.track ADD CONSTRAINT track_media_type_id_fkey
    FOREIGN KEY (mediatypeid) REFERENCES chinook.mediatype (mediatypeid) 
	CREATE INDEX track_media_type_id_idx ON chinook.track (mediatypeid);
----------------------A) DATA CLEANING,WRANGLING AND FEATURE ENGINEERING
---1.COMBINE NAMES for employee table
	ALTER TABLE chinook.employee
	ADD COLUMN fullname TEXT;
	
	UPDATE chinook.employee
	SET fullname = concat_ws(' ', firstname, lastname);

---2.COMBINE NAMES for customer table
	ALTER TABLE chinook.customer
	ADD COLUMN fullname TEXT;
	
	UPDATE chinook.customer
	SET fullname = concat_ws(' ', firstname, lastname);
---3. TRACK TIME(MINUTES)
	ALTER TABLE chinook.track
	ADD COLUMN minutes NUMERIC;

	UPDATE chinook.track
	SET minutes= milliseconds/60000;

---4. CHANGE TEXT TO DATE FORMAT
	ALTER TABLE chinook.employee
	ALTER COLUMN birthdate TYPE DATE
	USING LEFT(birthdate, 10)::DATE;

	ALTER TABLE chinook.employee
	ALTER COLUMN hiredate TYPE DATE
	USING LEFT(hiredate, 10)::DATE;

	ALTER TABLE chinook.invoice
	ALTER COLUMN invoicedate TYPE DATE
	USING LEFT(invoicedate, 10)::DATE;
---5) CHANGING BYTES TO KB,MB or GB
	SELECT MAX(bytes)
	FROM chinook.track;

	ALTER TABLE chinook.track
	ADD COLUMN sizecategory TEXT;

	UPDATE chinook.track
	SET sizecategory =
	    CASE
	        WHEN bytes < 1024 THEN 'B'
	        WHEN bytes < 1024 * 1024 THEN 'KB'
	        WHEN bytes < 1024 * 1024 * 1024 THEN 'MB'
	        ELSE 'GB'
	    END;
---6 EMPLOYEE EXPERIENCE
	ALTER TABLE chinook.employee
	ADD COLUMN experience NUMERIC;
	
	UPDATE chinook.employee
	SET experience= EXTRACT(YEAR FROM AGE(CURRENT_DATE, hiredate));
--TOTAL QUANTITY BOUGHT BASED ON INVOICE
	ALTER TABLE chinook.invoice
	ADD COLUMN quantity NUMERIC;

	UPDATE chinook.invoice i
	SET quantity = CEIL(i.total / il.unitprice)
	FROM chinook.invoiceline il
	WHERE i.invoiceid = il.invoiceid
	  AND il.unitprice > 0;
-----------------------------------ANALYSIS
---------------------------------------------	1. OVERVIEW
--Number of customers are 59
SELECT COUNT(*)
FROM chinook.customer;

--Number of total employees are 8 
SELECT COUNT(*)
FROM chinook.employee;
	--1. All employees are from Canada and Count Direct Reports per Manager
		SELECT 
		    m.employeeid AS manager_id,
		    m.fullname AS manager_name,
			m.title AS manager_title,
			m.experience AS manager_experience,
		    COUNT(e.employeeid) AS total
		FROM chinook.employee e
		JOIN chinook.employee m ON e.reportsto = m.employeeid
		GROUP BY m.employeeid, m.fullname,m.title,m.experience
		ORDER BY total DESC;
		/* 
		"manager_id"	"manager_name"	"manager_title"	"manager_experience"	"total"
				2	"Nancy Edwards"	"Sales Manager"		24							3
				6	"Michael Mitchell"	"IT Manager"	22							2
				1	"Andrew Adams"	"General Manager"	24							2
		*/
		
		--2 Number of employees per title/position
		SELECT title,COUNT(title) AS total
		FROM chinook.employee
		GROUP BY title;
		/*
		"title"	"total"
		"Sales Manager"	1
		"Sales Support Agent"	3
		"General Manager"	1
		"IT Manager"	1
		"IT Staff"	2
		*/
--Number of media types used are 5
SELECT COUNT(*)
FROM chinook.mediatype;

--Number of genres played are 25
SELECT COUNT(*)
FROM chinook.genre;

--Number of albums played are 347
SELECT COUNT(*)
FROM chinook.album;

--Number of artists  are 275
SELECT COUNT(*)
FROM chinook.artist;

--Total revenue earned is 2328.60
SELECT SUM(total) AS total
FROM chinook.invoice

---Total tracks played is 3503
SELECT COUNT(*)
FROM chinook.track

-----------------------------------TRACK,GENRE,ALBUM AND ARTIST PERFORMANCE
----TOP PERFORMING IN 
------1.GENRE
SELECT e.name AS genre, COUNT(m.genreid)AS total
FROM chinook.track m
JOIN chinook.genre e ON m.genreid =  e.genreid
GROUP BY e.name
ORDER BY total DESC;
/*
"genre"	"total"
"Rock"	1297
"Latin"	579
"Metal"	374
"Alternative & Punk"	332
"Jazz"	130
"TV Shows"	93
"Blues"	81
"Classical"	74
"Drama"	64
"R&B/Soul"	61
"Reggae"	58
"Pop"	48
"Soundtrack"	43
"Alternative"	40
"Hip Hop/Rap"	35
"Electronica/Dance"	30
"Heavy Metal"	28
"World"	28
"Sci Fi & Fantasy"	26
"Easy Listening"	24
"Comedy"	17
"Bossa Nova"	15
"Science Fiction"	13
"Rock And Roll"	12
"Opera"	1
*/
--TOP SELLING GENRES
SELECT g.name AS genre, SUM(i.total)AS sales
FROM chinook.genre g
JOIN chinook.track t ON t.genreid = g.genreid 
JOIN chinook.invoiceline li ON li.trackid=t.trackid
JOIN chinook.invoice i ON i.invoiceid =  li.invoiceid
GROUP BY g.name
ORDER BY sales DESC;
/*
"genre"	"sales"
"Rock"	7720.02
"Latin"	3472.55
"Metal"	2093.13
"Alternative & Punk"	1961.66
"TV Shows"	817.71
"Jazz"	746.46
"Drama"	544.61
"Blues"	429.66
"R&B/Soul"	338.62
"Reggae"	332.64
"Classical"	317.04
"Soundtrack"	242.55
"Pop"	239.75
"Alternative"	211.17
"Sci Fi & Fantasy"	198.87
"World"	182.18
"Hip Hop/Rap"	166.41
"Heavy Metal"	161.37
"Electronica/Dance"	149.62
"Easy Listening"	138.60
"Comedy"	112.30
"Science Fiction"	102.41
"Bossa Nova"	86.13
"Rock And Roll"	83.16
*/

--2. MEDIATYPE
SELECT e.name AS media_type, COUNT(m.mediatypeid)AS total
FROM chinook.track m
JOIN chinook.mediatype e ON m.mediatypeid =  e.mediatypeid
GROUP BY e.name
ORDER BY total DESC;
/*
"media_type"	"total"
"MPEG audio file"	3034
"Protected AAC audio file"	237
"Protected MPEG-4 video file"	214
"AAC audio file"	11
"Purchased AAC audio file"	7
*/
--3. TOP 5 ALBUM
SELECT e.title AS album, COUNT(m.albumid)AS total
FROM chinook.track m
JOIN chinook.album e ON m.albumid =  e.albumid
GROUP BY e.title
ORDER BY total DESC
LIMIT 6;
/*
"album"	"total"
"Greatest Hits"	57
"Minha Historia"	34
"Unplugged"	30
"Lost, Season 3"	26
"The Office, Season 3"	25
"Lost, Season 1"	25
*/
---LEADING TRACK FROM TOP 5 ALBUMS
WITH top_albums AS (
    SELECT
        a.albumid,
        a.title AS album,
        COUNT(t.trackid) AS total_tracks
    FROM chinook.album a
    JOIN chinook.track t ON a.albumid = t.albumid
    GROUP BY a.albumid, a.title
    ORDER BY total_tracks DESC
    LIMIT 5
)

SELECT *
FROM (
    SELECT
        a.album,
        a.total_tracks,
        t.name AS track,
        SUM(i.total) AS sales,
        ROW_NUMBER() OVER (
            PARTITION BY a.album
            ORDER BY SUM(i.total) DESC
        ) AS rn
    FROM top_albums a
    JOIN chinook.track t ON a.albumid = t.albumid
    JOIN chinook.invoiceline il ON t.trackid = il.trackid
	JOIN chinook.invoice i ON i.invoiceid= il.invoiceid
    GROUP BY
        a.albumid,
        a.album,
        a.total_tracks,
        t.trackid,
        t.name
) ranked
WHERE rn = 1
ORDER BY sales DESC;
/*
"album"				"total_tracks"		"track"						"sales"	
"The Office, Season 3"	25			"Phyllis's Wedding"				29.82	
"Lost, Season 3"		26			"Stranger In a Strange Land"	25.86	
"Greatest Hits"			57			"Mr. Cab Driver"				22.77	
"Minha Historia"		34			"Geni E O Zepelim"				14.85	
"Unplugged"				30			"Beira Mar"						14.85	
*/

--4.ARTIST
--TOP 10 PERFORMING ARTIST
SELECT a.name AS artist, COUNT(t.albumid)AS total
FROM chinook.track t
JOIN chinook.album b ON b.albumid =  t.albumid
JOIN chinook.artist a ON a.artistid =  b.artistid
GROUP BY a.name
ORDER BY total DESC
LIMIT 10;
/*
"artist"	"total"
"Iron Maiden"	213
"U2"	135
"Led Zeppelin"	114
"Metallica"	112
"Lost"	92
"Deep Purple"	92
"Pearl Jam"	67
"Lenny Kravitz"	57
"Various Artists"	56
"The Office"	53
*/
--TOP SELLING ARTISTS AND SALES
SELECT a.name AS artist, SUM(i.total) AS sales
FROM chinook.artist a
JOIN chinook.album b ON a.artistid = b.artistid
JOIN chinook.track t ON b.albumid = t.albumid
JOIN chinook.invoiceline il ON t.trackid = il.trackid
JOIN chinook.invoice i ON i.invoiceid = il.invoiceid
GROUP BY a.artistid, a.name
ORDER BY sales DESC
LIMIT 10
;
/*
"artist"	"sales"
"Iron Maiden"	1233.54
"U2"	895.59
"Lost"	833.70
"Led Zeppelin"	620.73
"Metallica"	599.94
"Deep Purple"	550.44
"Pearl Jam"	408.87
"Lenny Kravitz"	372.51
"Van Halen"	336.82
"The Office"	328.80
*/

--5) CUSTOMER
--TOP  10 CUSTOMERS WITH SALES MADE FROM THEM
SELECT c.fullname AS customer,c.city AS customer_city,c.country AS customer_country,
	SUM(i.quantity) AS quantity,SUM(i.total) AS sales,COUNT(i.invoiceid) AS transactions
FROM chinook.customer c
JOIN chinook.invoice i ON i.customerid=c.customerid
GROUP BY c.fullname,c.city,c.country
ORDER BY sales DESC
LIMIT 10;
/*
"customer"	"customer_city"	"customer_country"	"quantity"	"sales"	"transactions"
"Helena Holý"	"Prague"	"Czech Republic"	51	49.62	7
"Richard Cunningham"	"Fort Worth"	"USA"	36	47.62	7
"Luis Rojas"	"Santiago"	"Chile"	38	46.62	7
"Ladislav Kovács"	"Budapest"	"Hungary"	47	45.62	7
"Hugh O'Reilly"	"Dublin"	"Ireland"	35	45.62	7
"Frank Ralston"	"Chicago"	"USA"	32	43.62	7
"Fynn Zimmermann"	"Frankfurt"	"Germany"	45	43.62	7
"Julia Barnett"	"Salt Lake City"	"USA"	38	43.62	7
"Victor Stevens"	"Madison"	"USA"	44	42.62	7
"Astrid Gruber"	"Vienne"	"Austria"	34	42.62	7
*/
----TOP  10 CUSTOMERS WITH HIGHEST ORDERS/QUANTITY
SELECT c.fullname AS customer,c.city AS customer_city,c.country AS customer_country,
	c.company,SUM(i.quantity) AS quantity,COUNT(i.invoiceid) AS transactions
FROM chinook.customer c
JOIN chinook.invoice i ON i.customerid=c.customerid
GROUP BY c.fullname,c.city,c.country,c.company
ORDER BY quantity DESC
LIMIT 10;
/*
"customer"	"customer_city"	"customer_country"	"company"	"quantity"	"transactions"
"Helena Holý"	"Prague"	"Czech Republic"		51	7
"Ladislav Kovács"	"Budapest"	"Hungary"		47	7
"Fynn Zimmermann"	"Frankfurt"	"Germany"		45	7
"Victor Stevens"	"Madison"	"USA"		44	7
"Isabelle Mercier"	"Dijon"	"France"		42	7
"František Wichterlová"	"Prague"	"Czech Republic"	"JetBrains s.r.o."	42	7
"Jack Smith"	"Redmond"	"USA"	"Microsoft Corporation"	41	7
"Bjørn Hansen"	"Oslo"	"Norway"		41	7
"Jennifer Peterson"	"Vancouver"	"Canada"	"Rogers Canada"	40	7
"Joakim Johansson"	"Stockholm"	"Sweden"		40	7
*/
--6.NUMBER OF SERVICES OFFERED BY Sales Support Agent All from Calgary,Canada,state AB but different addresses
SELECT e.fullname,e.title,e.address,COUNT(c.supportrepid) AS services_offered
FROM chinook.employee e
JOIN chinook.customer c ON c.supportrepid= e.employeeid
GROUP BY e.fullname,e.title,e.address
ORDER BY services_offered DESC;
/*
"fullname"	"title"	"address"	"services_offered"
"Jane Peacock"	"Sales Support Agent"	"1111 6 Ave SW"	21
"Margaret Park"	"Sales Support Agent"	"683 10 Street SW"	20
"Steve Johnson"	"Sales Support Agent"	"7727B 41 Ave"	18
*/
-----7)TRACK
--AVG UNIT PRICE,LISTENING MINUTES (TRACK)
SELECT AVG(unitprice) AS avg_unit_price,AVG(minutes) AS listening_minutes
FROM chinook.track;
/*
"avg_unit_price"	"listening_minutes"
1.0508050242649158	6.55998686839851555895
*/
--BEST 10 PERFORMING TRACK BASED TOTAL QUANTITY ORDER and Sales made
SELECT t."name",SUM(i.quantity) AS quantity,SUM(i.total) AS sales
FROM chinook.track t
JOIN chinook.invoiceline il ON il.trackid=t.trackid
JOIN chinook.invoice i ON i.invoiceid=il.invoiceid
GROUP BY t."name"
ORDER BY sales DESC
LIMIT 10;
/*
"name"	"quantity"	"sales"
"The Trooper"	50	49.50
"Eruption"	46	45.54
"The Woman King"	36	43.77
"Walkabout"	36	43.77
"The Fix"	36	43.77
"Untitled"	38	37.62
"The Number Of The Beast"	35	34.65
"Sure Know Something"	33	32.67
"Where Eagles Dare"	32	31.68
"Phyllis's Wedding"	27	29.82
*/
--GEOGRAPHY
---TOP 10 SELLING COUNTRIES AND QUANTITY
SELECT c.country,SUM(i.quantity) AS quantity,SUM(i.total) AS sales
FROM chinook.customer c
JOIN chinook.invoice i ON i.customerid=c.customerid
GROUP BY c.country
ORDER BY sales DESC
LIMIT 10;
/*
"country"	"quantity"	"sales"
"USA"	495	523.06
"Canada"	306	303.96
"France"	194	195.10
"Brazil"	190	190.10
"Germany"	159	156.48
"United Kingdom"	114	112.86
"Czech Republic"	93	90.24
"Portugal"	73	77.24
"India"	74	75.26
"Chile"	38	46.62
*/
--TOP 10 SELLING TRACK BASED PER COUNTRIES, WITH QUANTITY AND SALES
WITH track_country AS (
SELECT c.country AS country,t.name AS track,SUM(i.quantity) AS total_quantity,SUM(i.total) AS total_sales,
	        ROW_NUMBER() OVER (
            PARTITION BY c.country 
            ORDER BY SUM(i.quantity) DESC, SUM(i.total) DESC
        ) AS country_rank
FROM chinook.customer c
JOIN chinook.invoice i ON i.customerid=c.customerid
JOIN chinook.invoiceline il ON il.invoiceid= i.invoiceid
JOIN chinook.track t ON t.trackid= il.trackid
GROUP BY c.country,t.name
)

SELECT 
    country,
    track,
    total_quantity AS quantity,
    total_sales AS sales
FROM track_country
WHERE country_rank = 1
ORDER BY sales DESC
LIMIT 10;
/*
"country"	"track"	"quantity"	"sales"
"USA"	"Heaven Can Wait"	29	28.71
"Sweden"	"Polly"	28	27.72
"Finland"	"Eruption"	28	27.72
"Brazil"	"Untitled"	28	27.72
"Germany"	"The Number Of The Beast"	28	27.72
"Czech Republic"	"The Moth"	27	25.86
"Canada"	"Good Golly Miss Molly"	23	22.77
"Ireland"	"Walk On"	11	21.86
"Hungary"	"Seu Balancê"	23	21.86
"Austria"	"All Along The Watchtower"	10	18.86
*/

--TOP 10 SELLING ALBUM BASED PER COUNTRIES, WITH QUANTITY AND SALES
WITH album_sales_per_country AS (
    SELECT 
        c.country,
        b.title AS album_title,
        SUM(i.quantity) AS total_quantity,
        SUM(i.total) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY c.country 
            ORDER BY SUM(i.quantity) DESC, SUM(i.total) DESC
        ) AS country_rank
    FROM chinook.customer c
    JOIN chinook.invoice i ON c.customerid = i.customerid
    JOIN chinook.invoiceline il ON i.invoiceid = il.invoiceid
    JOIN chinook.track t ON il.trackid = t.trackid
    JOIN chinook.album b ON t.albumid = b.albumid
    GROUP BY c.country, b.title
)
SELECT 
    country,
    album_title,
    total_quantity AS quantity,
    total_sales AS sales
FROM album_sales_per_country
WHERE country_rank = 1
ORDER BY sales DESC
LIMIT 10;

/*TOP 10 SELLING ARTIST BASED PER COUNTRIES, WITH QUANTITY AND SALES
"country"	"album_title"	"quantity"	"sales"
"Ireland"	"Lost, Season 2"	77	153.02
"USA"	"The Office, Season 3"	85	127.21
"Czech Republic"	"Lost, Season 1"	108	103.44
"Brazil"	"Greatest Hits"	70	69.30
"Hungary"	"The Office, Season 2"	69	65.58
"Austria"	"Lost, Season 1"	30	56.58
"Canada"	"Motley Crue Greatest Hits"	56	55.44
"United Kingdom"	"Barulhinho Bom"	56	55.44
"Finland"	"Greatest Hits"	55	54.45
"France"	"LOST, Season 4"	54	50.58
*/
---
WITH artist_track AS(
    SELECT 
        c.country,
        a.name AS artist,
        SUM(i.quantity) AS total_quantity,
        SUM(i.total) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY c.country 
            ORDER BY SUM(i.quantity) DESC, SUM(i.total) DESC
        ) AS country_rank
    FROM chinook.customer c
    JOIN chinook.invoice i ON c.customerid = i.customerid
    JOIN chinook.invoiceline il ON i.invoiceid = il.invoiceid
    JOIN chinook.track t ON il.trackid = t.trackid
    JOIN chinook.album b ON t.albumid = b.albumid
	JOIN chinook.artist a ON a.artistid = b.artistid
    GROUP BY c.country, a.name
	)

SELECT     
	country,
    artist,
    total_quantity AS quantity,
    total_sales AS sales
FROM artist_track
WHERE country_rank=1
ORDER BY sales DESC
LIMIT 10;
/*
"country"	"artist"	"quantity"	"sales"
"USA"	"Iron Maiden"	358	354.42
"Australia"	"Iron Maiden"	212	209.88
"Czech Republic"	"Lost"	216	206.88
"Germany"	"Iron Maiden"	196	194.04
"Portugal"	"Iron Maiden"	184	182.16
"Ireland"	"Lost"	88	174.88
"Austria"	"U2"	90	169.74
"Brazil"	"Pearl Jam"	154	152.46
"France"	"Various Artists"	126	124.74
"Canada"	"Metallica"	121	119.79
*/
