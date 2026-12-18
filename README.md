# Restaurant reservations and supplies (Prolog and Haskell)

This is a team project for Concepts of Programming Languages at the German University in Cairo. The scenario is a restaurant that takes reservations from groups, serves dishes made from recipes, and has to order the ingredients in time. We solved the reservation side in Prolog and the supplies and expenses side in Haskell.

The data that goes with the code (the Prolog facts, and the Haskell types and sample lists) came with the assignment and is not in this repo, so the files can't be run on their own.

## Prolog (reservations.pl)

The code expects facts like `group(Name, Size, Time)`, `tables([t(Name, Capacity), ...])`, `staff(Day, Count)`, `recipe(Dish, Ingredients)` and `order(Group, Dishes)`. A reservation is a term `res(Day, Time, Group, Table)`.

`check_staff/3` counts how many reservations share a day and time (`count_res/4`) and succeeds only if that number is not more than the staff available.

`group_ingredients/2` looks up what a group ordered and appends the ingredient lists of all those dishes. `needed_ingredients/2` builds on it and gives a list of `(Day, Ingredients)` pairs, one entry per day. If the second argument is unbound it generates the list, and if it is already given it compares both lists after sorting them with `msort/2`. Both checks use `var/1` and cuts to decide which mode to run in.

`schedule_all_reservations/2` is the main part. For every group it picks a day from the list of days, then a table that is big enough (`valid_table/2`), then checks that the table is free at that day and time (`table_free/4`) and that the staff limit is still respected. If one of those fails, Prolog backtracks and tries another day or table. This works the same way as the ingredients predicate: unbound schedule means generate, bound schedule means check. The result is sorted with `msort/2`.

For output, `write_reservations_to_csv/2` writes a file with the header `Day,Month,Time,Group,Table` and one line per reservation. `write_ingredients_to_csv/2` writes `Day,Month,Ingredients`, one line per day, with the ingredients separated by semicolons. Days are `day(D,M)` terms, which is why they are split into two columns.

## Haskell (supplies.hs)

The code uses the types from the assignment: a `Date` is a day, a `Month` and a year, an `Ingredient` is either a `SimpleIngredient` or a `Recipe` that contains more ingredients, a supply is a `(name, amount, price)` tuple, a `Delivery` is a date with its list of supplies, and an `Expense` is either an `Item` or a `Category` containing more expenses.

The first part is date handling. There are functions to convert a month to its number and back, to get the number of days in a month, to check whether one date is earlier than another (`neededEarly`), and to subtract a number of days from a date (`subtract_date`). The subtraction goes back through earlier months and across the start of the year when it has to. February always has 28 days, so leap years are not handled.

`calculateDeliveryDates` takes the date a dish is needed and a list of ingredients. It first flattens nested recipes into plain ingredient names (`simplify`), then looks each one up in `ingredient_info` and subtracts that ingredient's lead time from the date, which gives the day it has to be delivered.

`summarizeAllDeliveries` does this for a list of dates using the shopping list, and groups the results into deliveries. `insertInSummary` keeps the deliveries sorted by date, and `insertInSameDate` keeps the supplies inside one delivery sorted by name and increases the amount when the same supply shows up again.

For expenses, `getDeliveryExpenses` turns the deliveries into a "Food Supplies" category with one `Item` per supply. `calculateTotalExpenses` adds up a whole expense tree recursively with `foldr`, and `countCategoryItems` counts the items inside a category by name, including items in nested categories.

`mostPopularDish` takes a list of ordered dishes and returns the dish with the highest count. If there is a tie it returns all the tied dishes. It removes duplicates with `foldr`, counts each one with `filter`, and keeps those that match the maximum.

## Authors

Team project by Youmna Mahmoud and teammates.
