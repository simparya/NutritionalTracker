
#!/bin/bash

url="https://api.hfs.purdue.edu/menus/v2"
today=$(date +%Y-%m-%d)

echo "===== Purdue Dining Menu ====="
echo "Date: $today"
echo ""

# Display dining courts
echo "1. Earhart"
echo "2. Ford"
echo "3. Wiley"
echo "4. Windsor"
echo "5. Hillenbrand"

read -p "Choose a dining court: " choice

case $choice in
    1) court="Earhart" ;;
    2) court="Ford" ;;
    3) court="Wiley" ;;
    4) court="Windsor" ;;
    5) court="Hillenbrand" ;;
    *)
        echo "Invalid dining court."
        exit 1
        ;;
esac

# Download the menu
if ! curl -fsSL "$url/locations/$court/$today" -o menu.json; then
    echo "Could not download the menu."
    exit 1
fi

# Display available meals
echo ""
echo "Available meals at $court:"
jq -r '.Meals[].Name' menu.json

read -p "Enter a meal name: " meal

# Display food items
echo ""
echo "Food items for $meal:"

jq -r --arg meal "$meal" '
    .Meals[] |
    select(.Name == $meal) |
    .Stations[].Items[].Name
' menu.json

# Ask the user to select a food item
echo ""
read -p "Enter a food name: " food

# Find the ID of the selected food
id=$(jq -r --arg meal "$meal" --arg food "$food" '
    .Meals[] |
    select(.Name == $meal) |
    .Stations[].Items[] |
    select(.Name == $food) |
    .ID
' menu.json | head -n 1)

if [ -z "$id" ]; then
    echo "Food item not found."
    exit 1
fi

# Download nutritional information
if ! curl -fsSL "$url/items/$id" -o nutrition.json; then
    echo "Could not retrieve nutritional information."
    exit 1
fi

# Display nutritional information
echo ""
echo "===== Nutrition Facts ====="
echo "Food: $food"

if jq -e '.Nutrition | type == "array" and length > 0' nutrition.json > /dev/null 2>&1; then
    jq -r '.Nutrition[] |
        "\(.Name): \(.LabelValue // .Value // "Unavailable")"
    ' nutrition.json
else
    echo "Nutritional information is unavailable."
fi

echo "==========================="
