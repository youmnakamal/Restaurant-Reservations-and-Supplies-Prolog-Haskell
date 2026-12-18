
getMonthNum :: Month -> Int

getMonthNum Jan = 1
getMonthNum Feb = 2
getMonthNum Mar = 3
getMonthNum Apr = 4
getMonthNum May = 5
getMonthNum Jun = 6
getMonthNum Jul = 7
getMonthNum Aug = 8
getMonthNum Sep = 9
getMonthNum Oct = 10
getMonthNum Nov = 11
getMonthNum Dec = 12


getMonthFromNum :: Int -> Month

getMonthFromNum 1 = Jan
getMonthFromNum 2 = Feb
getMonthFromNum 3 = Mar
getMonthFromNum 4 = Apr
getMonthFromNum 5 = May
getMonthFromNum 6 = Jun
getMonthFromNum 7 = Jul
getMonthFromNum 8 = Aug
getMonthFromNum 9 = Sep
getMonthFromNum 10 = Oct
getMonthFromNum 11 = Nov
getMonthFromNum 12 = Dec
 
getNumOfDaysInMonth :: Month -> Int
getNumOfDaysInMonth Jan = 31
getNumOfDaysInMonth Feb = 28
getNumOfDaysInMonth Mar = 31
getNumOfDaysInMonth Apr = 30
getNumOfDaysInMonth May = 31
getNumOfDaysInMonth Jun = 30
getNumOfDaysInMonth Jul = 31
getNumOfDaysInMonth Aug = 31
getNumOfDaysInMonth Sep = 30
getNumOfDaysInMonth Oct = 31
getNumOfDaysInMonth Nov = 30
getNumOfDaysInMonth Dec = 31


--Need a earlier than date b
neededEarly:: Date->Date->Bool
neededEarly (d,m,y) (d2,m2,y2) = if y<y2 then True 
	else if y==y2 && getMonthNum m< getMonthNum m2 
	then True else if y==y2 &&  m==m2 && d<d2 then True else False


get_price:: String->[(String, Int, Price)]->Price
get_price _ [] = 0
get_price s ((string, int, price):xs)= if s==string then price 
	else get_price s xs	


--calculateDeliveryDates :: Date-> [Ingredient]-> [(Date, (String, Price))]

--calculateDeliveryDates d l= helper_dates d l (shopping_list)

simplify :: [Ingredient] -> [String]
simplify []=[]
simplify ((SimpleIngredient s):t)= s:(simplify t)
simplify ((Recipe string ingredients):t2)= simplify ingredients


get_simplified_list::  [Ingredient]->[String]
get_simplified_list [] = []
get_simplified_list (s:st)= simplify [s] ++get_simplified_list st

subtract_date:: Date->Int->Date

subtract_date (d,m,y) num = if (d-num<=0) then 
	if m==Jan then subtract_date(31,Dec,y-1) (num-d)
	else subtract_date(getNumOfDaysInMonth (getMonthFromNum((getMonthNum m)-1)),getMonthFromNum((getMonthNum m)-1),y)  (num-d)
	else (d-num,m,y)
	
findIng:: Date-> String->[(String, Int, Price)]-> [(Date, (String, Price))]
findIng _ _ []=[]
findIng d ing ((name, num, price):t)= if (ing==name) then [(subtract_date d num, (name, price))]
	else findIng d ing t

	
calculateDeliveryDatesHelper::Date-> [String]-> [(Date, (String, Price))]
calculateDeliveryDatesHelper _ []=[]
calculateDeliveryDatesHelper d (h:t)= findIng d h ingredient_info++calculateDeliveryDatesHelper d t

calculateDeliveryDates :: Date-> [Ingredient]-> [(Date, (String, Price))]
calculateDeliveryDates d i= calculateDeliveryDatesHelper d  (get_simplified_list i)

insertInSameDate::(String,Price)->[Supply]->[Supply]
insertInSameDate (s, p) []=[(s,1,p)]
insertInSameDate (name1, price1) ((name2,amount,price2):tSupply)=
	if name1==name2 then ((name2,amount+1,price2):tSupply)
	else if name1<name2 then  [(name1,1,price1)]++((name2,amount,price2):tSupply)
	else [(name2,amount,price2)]++ (insertInSameDate (name1, price1) (tSupply))



insertInSummary::Date->(String, Price)->[Delivery]->[Delivery]
insertInSummary d (s, p) []=[(d,[(s,1,p)])]
insertInSummary date1 (name1, price1) ((date2,same):tDate)=
	if date1==date2 then [(date2,(insertInSameDate (name1, price1) same))]++tDate
	else if neededEarly date1 date2 then [(date1,[(name1,1,price1)])]++((date2,same):tDate)
	else  [(date2,same)]++(insertInSummary date1 (name1, price1) tDate) 
	
forEachDate:: Date-> [(Date, [Ingredient])]->[(Date, (String, Price))]

forEachDate _ []=[]
forEachDate d1 ((d2,ing):t)= if d1==d2 then calculateDeliveryDates d1 ing ++ forEachDate d1 t
	else forEachDate d1 t

summarizeForAllDays :: [Date]-> [(Date, (String, Price))]

summarizeForAllDays []=[]
summarizeForAllDays (h:t)= (forEachDate h  shopping_list)++ (summarizeForAllDays t)
 
summarizeHelper:: [(Date, (String, Price))]->[Delivery]
summarizeHelper []=[]
summarizeHelper ((date,(string, price)):t)= insertInSummary date (string, price) (summarizeHelper t)

summarizeAllDeliveries :: [Date]-> [Delivery]
summarizeAllDeliveries []=[]
summarizeAllDeliveries dates= summarizeHelper (summarizeForAllDays dates)


catForEachDay::Date->[Supply]->[Expense]
catForEachDay _ []=[]
catForEachDay d  (((name, number, price)):t)= [Item name price d]++(catForEachDay d t)

catForAll::[Delivery]->[Expense]
catForAll[]=[]
catForAll ((d,list):t)= (catForEachDay d list)++(catForAll t) 

getDeliveryExpenses :: [Delivery]-> Expense
getDeliveryExpenses list= Category "Food Supplies"  (catForAll list)

mostPopularDish :: [String]-> [String]
mostPopularDish []=[]
mostPopularDish dishes = filter mostRepeated unique_dishes
  where
    unique_dishes = foldr removeDuplicates [] dishes
    removeDuplicates x acc = if x `elem` acc then acc else x : acc
    freq x = length (filter (== x) dishes)
    maxFreq = maximum (map freq unique_dishes)
    mostRepeated x = freq x == maxFreq
--e
calculateTotalExpenses :: Expense -> Price

calculateTotalExpenses (Item _ price _) = price

calculateTotalExpenses (Category _ expenses) =
    foldr (+) 0 (map(calculateTotalExpenses) expenses)
	
	
countInCatgorty :: [Expense]->Int
countInCatgorty []=0
countInCatgorty ((Item _ _ _):t)=1+countInCatgorty t
countInCatgorty ((Category _ list):t)=countInCatgorty list+countInCatgorty t

helpercountCategoryItems :: String-> [Expense]-> Int
helpercountCategoryItems name []=0
helpercountCategoryItems name ((Item _ _ _):t)=0
helpercountCategoryItems name ((Category n2 (h:t)):t2)= if (name==n2) then countInCatgorty (h:t)
else (helpercountCategoryItems name (h:t))+ (helpercountCategoryItems name t2)

countCategoryItems :: String-> Expense-> Int

countCategoryItems name (Category n2 list)= if (name==n2) then countInCatgorty list
	else helpercountCategoryItems name list

