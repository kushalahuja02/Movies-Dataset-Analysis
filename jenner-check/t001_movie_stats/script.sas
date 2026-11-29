/* Movies Dataset Analysis Using SAS.sas (Kushal Ahuja), data preparation and summary steps.
   Adapted only to run standalone: the libname and the two PROC IMPORT steps are replaced
   by small inline copies of metadata-easier.csv and keywords.csv; the analysis steps are the original ones. */

data practice_metadata;
	infile datalines dlm=',' dsd truncover;
	input id original_title :$30. title :$30. release_date :yymmdd10. vote_average vote_count
	      genres :$20. popularity budget revenue runtime;
	format release_date yymmdd10.;
datalines;
862,Toy Story,Toy Story,1995-10-30,7.7,5415,Animation,21.9,30000000,373554033,81
8844,Jumanji,Jumanji,1995-12-15,6.9,2413,Adventure,17.0,65000000,262797249,104
15602,Grumpier Old Men,Grumpier Old Men,1995-12-22,6.5,92,Romance,11.7,0,0,101
31357,Waiting to Exhale,Waiting to Exhale,1995-12-22,6.1,34,Drama,3.9,16000000,81452156,127
11862,Father of the Bride Part II,Father of the Bride Part II,1995-02-10,5.7,173,Comedy,8.4,0,76578911,106
949,Heat,Heat,1995-12-15,7.7,1886,Thriller,17.9,60000000,187436818,170
11860,Sabrina,Sabrina,1995-12-15,6.2,141,Romance,6.7,58000000,0,127
10858,Nixon,Nixon,1995-12-22,7.1,72,Drama,5.0,0,0,192
1408,Cutthroat Island,Cutthroat Island,1995-12-22,5.7,137,Action,7.3,98000000,10017322,119
524,Casino,Casino,1995-11-22,7.8,1343,Drama,10.2,52000000,116112375,178
4584,Sense and Sensibility,Sense and Sensibility,1995-12-13,7.2,364,Romance,10.7,16500000,135000000,136
5,Four Rooms,Four Rooms,1995-12-09,6.5,539,Comedy,9.0,4000000,4300000,98
9273,Ace Ventura,Ace Ventura: When Nature Calls,1995-11-10,6.1,1128,Comedy,10.1,30000000,212385533,90
11517,Money Train,Money Train,1995-11-21,5.4,224,Action,6.2,68000000,35431113,110
8012,Get Shorty,Get Shorty,1995-10-20,6.5,223,Thriller,9.2,30250000,115101622,105
863,Toy Story 2,Toy Story 2,1999-10-30,7.3,3914,Animation,23.6,90000000,497366869,92
10193,Toy Story 3,Toy Story 3,2010-06-16,7.6,4710,Animation,24.5,200000000,1063171911,103
301528,Toy Story 4,Toy Story 4,2019-06-18,7.5,2500,Animation,28.1,200000000,1073394593,100
680,Pulp Fiction,Pulp Fiction,1994-09-10,8.3,8670,Thriller,140.9,8000000,213928762,154
27205,Inception,Inception,2010-07-14,8.1,14075,Thriller,29.1,160000000,825532764,148
;
run;

data practice_keywords;
	infile datalines dlm=',' dsd truncover;
	input id keywords :$40.;
datalines;
524,gambling
680,hitman
862,jealousy
863,toy
949,robbery
8844,board game
10193,toy
15602,fishing
27205,dream
301528,toy
;
run;

proc sort data=practice_metadata out=practice_metadata_sorted;
	by id;
run;

data metadata_keywords;
	merge practice_metadata_sorted practice_keywords;
	by id;
run;

*removing duplicates;

proc sort data=metadata_keywords nodupkey;
	by id;
run;

/* 1*/
data review;
	set metadata_keywords;
	keep original_title release_date vote_average;
	where release_date is not missing;
run;

title Average Review;
proc means data=review;
	var vote_average;
	label vote_average= "Vote Average";
run;

proc sort data=review;
	by descending release_date;
run;

/*Which genre are popular */

data genre;
	set metadata_keywords;
	keep genres popularity release_date;
	where genres is not missing;
run;

data populargenre;
	set metadata_keywords;
	keep popularity genres;
run;

proc sort data=populargenre;
	by descending popularity;
	where genres is not missing;
run;

proc freq data=populargenre order=freq;
	tables genres / noprint nocum out=list_values;
run;

title Popular genres;
proc print data=list_values (obs=20);
	where genres is not missing;
run;

*To know the change in popularity of drama;

data drama_genre;
	set metadata_keywords;
	where genres contains 'Drama';
run;

/*Does production budget relate to popularity?*/

data correlation;
	set metadata_keywords;
	keep budget popularity;
	where budget is not missing;
	where popularity is not missing;
	label 
	budget="Budget"
	popularity="Popularity";
run;
title Relation between Production budget and Popularity;
proc corr data=metadata_keywords;
	var budget popularity;
	where budget is not missing;
	where popularity is not missing;
run;

/* Conditional processing for classifying the movie revenue*/
data revenue_new;
	set metadata_keywords;
	length Gross $20;
	format revenue dollar30.;
	where title is not missing and revenue is not missing and revenue ~=0;

	if revenue < 50000000 then
		Gross='Good';
	else if revenue > 50000000 and revenue < 100000000 then
		Gross='Blockbuster';
	else
		Gross='Top Grossing ';
run;

title Gross Revenue of Movies;
proc print data=revenue_new (obs=20);
	var id title Gross;
run;

*Analysis by using proc univariate;

title1 "Budget Analysis";
proc univariate data=metadata_keywords;
	var budget;
	where budget is not missing;

output out= maximum_budget
max= budget;
run;

proc print data = maximum_budget;
run;

*Classifying the vote count in character format by Custom formatting for easy understanding;

proc format;
	value vote_average low -<400 = "small"
						 400- <900 = "medium"
						 900- high = "large"
						 ;
run; 

data vote_format;
	set metadata_keywords;
	format  vote_count vote_average.;
	
	keep title vote_count ;
run;

title Vote Count classification;
proc print data=vote_format(obs=30);
run;

*Use of funtions to see the  vote;

data data total_vote;
set metadata_keywords;
Totalvote= sum (vote_count * vote_average);
run;

title Votes for movies;
proc print data=total_vote (obs=10);
var totalvote vote_count vote_average title;
run;
