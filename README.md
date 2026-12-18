# Restaurant Reservations and Supply Management (Prolog + Haskell)

A two-part team project for the **Concepts of Programming Languages** course at the German University in Cairo (GUC). The same restaurant scenario is solved twice, once in each language, to show how logic programming and functional programming approach a problem differently.

## Part 1: Reservations and ingredients in Prolog (`reservations.pl`)

Logic-programming solution that works on a knowledge base of groups, tables, staff, dishes and recipes.

- **Staff check** (`check_staff/3`): makes sure the number of reservations at a given day and time does not exceed the staff available.
- **Ingredients per group** (`group_ingredients/2`): collects the ingredients of every dish a group ordered.
- **Ingredients per day** (`needed_ingredients/2`): groups the ingredients needed across all reservations by day. It can generate the list or check a given one.
- **Automatic scheduling** (`schedule_all_reservations/2`): assigns every group a day and a table. A table must be big enough for the group and free at that time, and the staff limit must still hold. This uses Prolog's backtracking search.
- **CSV export** (`write_reservations_to_csv/2`, `write_ingredients_to_csv/2`): writes the schedule and the ingredient lists to CSV files.

## Part 2: Supplies and expenses in Haskell (`supplies.hs`)

Functional-programming solution for ordering supplies and tracking costs.

- **Date helpers**: month number conversions, days in a month, comparing dates (`neededEarly`) and subtracting days from a date (`subtract_date`), including crossing month and year boundaries.
- **Delivery dates** (`calculateDeliveryDates`): breaks nested recipes down into simple ingredients and works out when each one must be delivered, based on its lead time.
- **Delivery summary** (`summarizeAllDeliveries`): merges deliveries by date, counts the quantity of each supply and keeps everything sorted.
- **Expenses** (`getDeliveryExpenses`): builds a "Food Supplies" expense category from the deliveries.
- **Expense tools**: `calculateTotalExpenses` totals a nested expense tree, and `countCategoryItems` counts the items in a category.
- **Most popular dish** (`mostPopularDish`): finds the dish (or dishes, on a tie) ordered most often.

## Concepts practised

- Prolog: facts and rules, recursion, backtracking, list processing, file I/O
- Haskell: algebraic data types, pattern matching, recursion, higher-order functions (`map`, `filter`, `foldr`), where clauses

## Note

The data (the knowledge base of groups, tables, staff and recipes, and the Haskell type definitions and sample lists) came with the course assignment and is **not included** in this repository, so these files cannot be run on their own.

## Authors

Team project by **Youmna Mahmoud** and teammates.
[GitHub](https://github.com/youmnakamal)
