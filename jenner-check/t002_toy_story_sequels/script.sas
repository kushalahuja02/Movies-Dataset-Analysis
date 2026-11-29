/* Movies Dataset Analysis Using SAS.sas (Kushal Ahuja), Toy Story sequel comparison and Thriller macro-variable steps.
   Adapted only to run standalone: the libname and the two PROC IMPORT steps are replaced
   by small inline copies of metadata-easier.csv and keywords.csv; the analysis steps are the original ones. The inline data is merged exactly as in the original.. */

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

proc sort data=metadata_keywords nodupkey;
	by id;
run;

*Evluating if the movie sequels are good as the orignal ones by analysing ratings of Toy Story;

	data toy_story;
set metadata_keywords;
where title contains 'Toy Story';
keep title  popularity release_date ;
run;

/* Compute axis ranges */
proc means data=WORK.TOY_STORY noprint;
	class title / order=data;
	var popularity release_date;
	output out=_BarLine_(where=(_type_ > 0)) sum(popularity release_date)=resp1 
		resp2;
run;

/* Compute response min and max values (include 0 in computations) */
data _null_;
	retain respmin 0 respmax 0;
	retain respmin1 0 respmax1 0 respmin2 0 respmax2 0;
	set _BarLine_ end=last;
	respmin1=min(respmin1, resp1);
	respmin2=min(respmin2, resp2);
	respmax1=max(respmax1, resp1);
	respmax2=max(respmax2, resp2);

	if last then
		do;
			call symputx ("respmin1", respmin1);
			call symputx ("respmax1", respmax1);
			call symputx ("respmin2", respmin2);
			call symputx ("respmax2", respmax2);
			call symputx ("respmin", min(respmin1, respmin2));
			call symputx ("respmax", max(respmax1, respmax2));
		end;
run;

*Using Macro;
	
	data thriller_genre;
	set metadata_keywords;
	keep genres popularity;
	where genres contains "Thriller";
	run;
	
%let genre_group = Thriller;
title Thriller Genre Movies Popularity;

proc print data=thriller_genre (obs=10);
	where genres="&genre_group";
run;
