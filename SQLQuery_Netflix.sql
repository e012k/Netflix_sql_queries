--Netflix Query
use netflix_db;

select * from netflix_titles;

--1  count the number of movies vs tv shows

    select type, count(*) as total_count 
     from netflix_titles
       group by type;

--2  find the most common rating for movies and tv shows


with rating_counts as(
select type,
rating,count(*) as freq
from netflix_titles
group by type, rating
),
ranked as(
select type ,rating, freq,
rank() over(Partition by type order by freq desc) as ranking
from rating_counts
)
select * from ranked where ranking = 1;



--3  list all the movies released in a specific year(eg. 2000)


select * from netflix_titles
where release_year = 2020 and type='Movie';


--4  find the top 5 countries with the most content on netflix


SELECT TOP 5 
       LTRIM(RTRIM(value)) AS country,
       COUNT(*) AS content_count
FROM netflix_titles
CROSS APPLY STRING_SPLIT(country, ',')
WHERE country IS NOT NULL
GROUP BY LTRIM(RTRIM(value))
ORDER BY content_count DESC;


--5  identify the longest movie or tv show duration


select *
from netflix_titles
where type='Movie'
       and duration = (select max(duration) from netflix_titles);


--6  find content added in the last 5 years


select * from netflix_titles
where
date_added >= DATEADD(YEAR, -5, GETDATE());


--7  find all the movies/tv shows by director'Rajiv Chilaka'

select * 
from netflix_titles
where director like '%Rajiv Chilaka%';


--8  list all the tv shows with more than 5 seasons


select * from 
netflix_titles
where 
type = 'TV Show'  
  AND CAST(REPLACE(REPLACE(duration, ' Seasons', ''), ' Season', '') AS INT) > 5;


--9  count the number of content items in each genre


SELECT listed_in AS genre,
       COUNT(*) AS content_count
FROM netflix_titles
GROUP BY listed_in
ORDER BY content_count DESC;



--10 find each year and the average numbers of content release in india on netflix. return top 5 year with highest average content release.

SELECT TOP 5 
       release_year,
       COUNT(*) * 1.0 AS avg_content_release
FROM netflix_titles
WHERE country LIKE '%India%'
GROUP BY release_year
ORDER BY avg_content_release DESC;



--11 list all movies that are documentaries


select *
from netflix_titles
where type = 'Movie' and 
listed_in like '%Documentaries%';



--12 find all content without a director


select * 
from netflix_titles
where director is null;


--13 find how many movies actor 'Salman Khan' appeared in last 10 years


select * from netflix_titles
where type= 'Movie' and cast like '%Salman Khan%' and 
release_year >= YEAR(GETDATE())-10;

--14 find the top 10 actors who have appeared in the highest number of movies produced in 'India';


SELECT TOP 10 
       LTRIM(RTRIM(value)) AS actor,
       COUNT(*) AS movie_count
FROM netflix_titles
CROSS APPLY STRING_SPLIT(cast, ',')
WHERE type = 'Movie'
  AND country LIKE '%India%'
GROUP BY LTRIM(RTRIM(value))
ORDER BY movie_count DESC;



--15 categorize the content based on the presence of the keywords 'Kill' and 'violence' in
--   the description field.Label Content containing these keywords as 'Bad' and all other
--   content as 'Good'. Count how many items fall into each category


with new_table as (
select * ,
case when description like '%kill%' 
or description like '%violence%'
then 'Bad_Content' 
else 'Good_Content' 
end category
from netflix_titles)

select category, count(*) as total_content 
from new_table group by category;
