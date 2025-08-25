-- checking table import

select * FROM coviddeaths
where continent is not null
order by 3,4;

select * from covidvaccinations
where continent is not null
order by 3,4;

-- relevant data

select location, date, total_cases, new_cases, total_deaths, population
 FROM coviddeaths
where continent is not null
order by 1,2;

-- total cases vs. total deaths

select location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 AS death_percentage
 FROM coviddeaths
 where continent is not null
and location like '%States%'
order by 1,2;

-- total cases vs. total population

select location, date, population, total_cases, (total_cases/population)*100 AS percent_population_infected
 FROM coviddeaths
 where continent is not null
-- and location like '%states%'
order by 1,2;

-- highest infection rate by country

select location, population, MAX(total_cases) as highest_infection_count, MAX((total_cases/population))*100 AS percent_population_infected
 FROM coviddeaths
 where continent is not null
 -- and location like '%states%'
 group by location, population
-- order by percent_population_infected desc;
order by location;

-- countries with highest death count per population

select location, MAX(cast((total_deaths) as INT)) as total_death_count
 FROM coviddeaths
 where continent is null
 -- and location like '%states%'
 group by continent, location
order by total_death_count desc;

-- broken down by continent

select continent, MAX(cast((total_deaths) as INT)) as total_death_count
 FROM coviddeaths
 where continent is not null
 -- and location like '%states%'
 group by continent
order by total_death_count desc; 

-- global numbers

select sum(new_cases) as total_cases, sum(new_deaths), Sum(new_deaths)/sum(new_cases)*100 as death_percentage
from coviddeaths
where continent is not null
--group by date
order by 1,2;

-- total population vs. vaccinations
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
from coviddeaths dea
join covidvaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
where dea.continent is not null
order by 2,3;


-- CTE

with popvsvac (continent, location, date, population, new_vaccinations, rollingpeoplevaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
from coviddeaths dea
join covidvaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
where dea.continent is not null
--order by 2,3
)
select *, (rollingpeoplevaccinated/population)*100 as percentageofpopvaccinated
from popvsvac;

-- temp table
drop table if exists percentpopulationvaccinated;
create table percentpopulationvaccinated
(
continent varchar(255),
location varchar(255),
date date,
population numeric,
new_vaccinations numeric,
rollingpeoplevaccinated numeric
);

Insert into percentpopulationvaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
from coviddeaths dea
join covidvaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
where dea.continent is not null
--order by 2,3
;
select *, (rollingpeoplevaccinated/population)*100 as percentageofpopulationvaccinated
from percentpopulationvaccinated;

-- create view for visualizations

create view vaccinationpercentage as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
from coviddeaths dea
join covidvaccinations vac
	on dea.location=vac.location
	and dea.date=vac.date
where dea.continent is not null
--order by 2,3
;