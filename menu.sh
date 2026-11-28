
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

# Search for food by keyword
echo ""
read -p "Search for a food: " keyword

if [ -z "$keyword" ]; then
    echo "Please enter a keyword."
    exit 1
fi

# Save matching food items
jq --arg meal "$meal" --arg keyword "$keyword" '
    [.Meals[] |
    select(.Name == $meal) |
    .Stations[].Items[] |
    select(.Name | ascii_downcase | contains($keyword | ascii_downcase))]
' menu.json > results.json

# Count matching items
total=$(jq 'length' results.json)

if [ "$total" -eq 0 ]; then
    echo "No matching food items found."
    exit 1
fi

# Display search results
echo ""
echo "===== Search Results ====="

for ((i=0; i<total; i++)); do
    name=$(jq -r ".[$i].Name" results.json)
    echo "$((i+1)). $name"
done

read -p "Choose a food number: " choice

# Check the selected number
if ! [[ "$choice" =~ ^[1-9][0-9]*$ ]] || [ "$choice" -gt "$total" ]; then
    echo "Invalid choice."
    exit 1
fi

index=$((choice-1))

# Get the selected food name and ID
food=$(jq -r ".[$index].Name" results.json)
id=$(jq -r ".[$index].ID" results.json)

# Download nutritional information
if ! curl -fsSL "$url/items/$id" -o nutrition.json; then
    echo "Could not retrieve nutritional information."
    exit 1
fi

# Display nutrition facts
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
