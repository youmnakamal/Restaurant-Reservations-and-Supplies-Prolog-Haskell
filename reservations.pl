check_staff(Day, Time, Reservations):-
    count_res(Day, Time, Count, Reservations),
    staff(Day, C2),
    C2 >= Count.
 
count_res(_, _, 0, []) :- !.
count_res(Day, Time, Count, [res(Day, Time, _, _)|T]) :- !,
    count_res(Day, Time, C2, T),
    Count is C2 + 1.
count_res(Day, Time, Count, [_|T]) :-
    count_res(Day, Time, Count, T).
 
 
group_ingredients(GroupName, Ingredients) :-
    order(GroupName, DishNames),
    dish_ingredient(DishNames, Ingredients).
 
dish_ingredient([], []).
dish_ingredient([H|T], Ingredients) :-
    recipe(H, I1),
    dish_ingredient(T, R),
    append(I1, R, Ingredients).
 
 
needed_ingredients(Reservations, AllIngredients) :-
    var(AllIngredients), !,
    ing_all(Reservations, [], AllIngredients).

needed_ingredients(Reservations, AllIngredients) :-
    \+ var(AllIngredients),
    ing_all(Reservations, [], Generated),
     check_each_day(Generated, AllIngredients).
 
ing_all([], Acc, Acc).
ing_all(Reservations, Acc, AllIngredients):-
    Reservations = [res(Day,Time,_,_)|T],
    ing_for_day(Day, Reservations, [], IngList),
    remove_day(Day, Reservations, Remaining),
    append(Acc, IngList, NewAcc),
    ing_all(Remaining, NewAcc, AllIngredients).

check_each_day([],[]).
check_each_day([(D, Ing)|T], [(D, Ing2)|T2]) :-
    msort(Ing, Sorted),
    msort(Ing2, Sorted),
    check_each_day(T, T2).
 
ing_for_day(Day, [], Acc, [(Day, Acc)]).
ing_for_day(Day, [res(Day,_,GroupName,_)|T], Acc, Result):- 
    group_ingredients(GroupName, Ing),
    append(Acc, Ing, NewAcc),
    ing_for_day(Day, T, NewAcc, Result).
ing_for_day(Day, [res(D2,_,GroupName,_)|T], Acc, Result):-
	D2\=Day,
    ing_for_day(Day, T, Acc, Result).
 
remove_day(_, [], []).
remove_day(Day, [res(Day,Time,_,_)|T], Out):- !,
    remove_day(Day, T, Out).
remove_day(Day, [H|T], [H|Out]):-
    remove_day(Day, T, Out).
 
 
 
write_reservations_to_csv(Filename, Schedule):-
	open(Filename, write, Stream),
	write(Stream, 'Day,Month,Time,Group,Table'),
	nl(Stream),
	write_schedule(Stream, Schedule),
	close(Stream).
 
write_schedule(_, []).
write_schedule(Stream, [res(day(D,M), Time, GroupName, TableName)|T]):-
	write(Stream, D), 
	write(Stream, ','),
    write(Stream, M), 
	write(Stream, ','),
    write(Stream, Time),
	write(Stream, ','),
    write(Stream, GroupName),
	write(Stream, ','),
    write(Stream, TableName),
	nl(Stream),
    write_schedule(Stream, T).

write_ingredients_to_csv(Filename, AllIngredients):-
	open(Filename, write, Stream),
	write(Stream, 'Day,Month,Ingredients'),
	nl(Stream),
	write_ingredients(Stream, AllIngredients),
	close(Stream).

write_ingredients(_, []).
write_ingredients(Stream, [(day(D,M), Ingredients)|T]):-
	write(Stream, D), 
	write(Stream, ','),
    write(Stream, M), 
	write(Stream, ','),
	write_each_list(Stream, Ingredients),
	nl(Stream),
	write_ingredients(Stream, T).

write_each_list(_,[]).
write_each_list(Stream,[H]):-
	write(Stream,H).
write_each_list(Stream,[H|T]):-
	write(Stream,H),
	write(Stream,';'),
	write_each_list(Stream,T).
	
	
	


all_groups(Groups) :-
    findall(Name, group(Name,Num, Time), Groups).

schedule_all_reservations(Days, Schedule) :-
    var(Schedule), !,
    all_groups(Groups),
    assign_all(Groups, Days, [], Sch),
    msort(Sch, Schedule).

schedule_all_reservations(Days, Schedule) :-
    \+ var(Schedule),
    all_groups(Groups),
    assign_all(Groups, Days, [], Sch),
    msort(Sch, Sorted),
    msort(Schedule, Sorted).
	
valid_table(GroupName, TableName) :-
    group(GroupName, Count, Time),
    tables(TableList),
    member(t(TableName, Capacity), TableList),
    Capacity >= Count.

table_free(Day, Time, TableName, Acc) :-
    \+ member(res(Day, Time, _, TableName), Acc).

assign_all([],_,_,[]).
assign_all([GName|T], Days, Acc, [Res | Rest]) :-
    group(GName, _, Time),
    member(Day, Days),
    valid_table(GName, TableName),
    Res = res(Day, Time, GName, TableName),
    table_free(Day, Time, TableName, Acc),
    check_staff(Day, Time, [Res | Acc]),
    assign_all(T, Days, [Res | Acc], Rest).
