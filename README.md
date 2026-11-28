# NutritionalTracker CLI

A Bash command-line tool designed to help Purdue students check dining court menus and nutritional information without opening the Purdue Menu app.

## The Problem

Finding nutritional information for Purdue dining court meals requires students to navigate the Purdue Menu app or website, which can be complicated. This project aims to make that information easier to access directly from a terminal, especially for students tracking calories or protein.

## How It Works

Version 1.0 allows users to:

- View today's menu at Earhart, Ford, Wiley, Windsor, or Hillenbrand for a published meal.
- Search for food items by name.
- View published calories, protein, carbohydrates, and fat, when available.
- Receive clear messages for invalid input, unavailable menus, or missing nutrition values.

The application uses `curl` to request menu information and `jq` to extract fields from the returned JSON.


## Tech Stack

- **Language:** Bash
- **Commands/tools:** `curl` for HTTP requests and `jq` for JSON processing
- **Data source:** Purdue Dining Menu API
- **Development:** Visual Studio Code, Git, and GitHub

## Setup

You need Bash, Git, `curl`, `jq`, and an internet connection.

On Windows, use Git Bash (or WSL). If `jq` is missing, run the following in PowerShell and restart your terminal:

```powershell
winget install --id jqlang.jq -e
```

On Ubuntu or WSL Ubuntu, install the dependencies with:

```bash
sudo apt update
sudo apt install git curl jq
```

Clone the repository and enter the project folder:

```bash
git clone https://github.com/simparya/NutritionalTracker.git
cd NutritionalTracker
```

Check that the required commands are available:

```bash
bash --version
curl --version
jq --version
```

## Usage

Start the program in your Bash terminal:

```bash
bash menu.sh
```

1. Choose a dining court by entering its number (1–5).
2. Enter a meal name exactly as displayed, such as `Lunch`.
3. Enter a food keyword, such as `chicken`. The search accepts partial names and ignores capitalization.
4. Choose a food from the numbered search results.
5. View the available nutritional information in the terminal.

Run `bash menu.sh` again to look up another food item.

### Example

```text
Choose a dining court: 1
Enter a meal name: Lunch
Search for a food: chicken

===== Search Results =====
1. Grilled Chicken
2. Chicken Sandwich
Choose a food number: 1

===== Nutrition Facts =====
Food: Grilled Chicken
...
```

This is an illustrative example. Menu items and nutrition values depend on what Purdue publishes that day.

The script creates or overwrites `menu.json`, `results.json`, and `nutrition.json` in the project directory. These are generated data files.

### Troubleshooting

- If you see `jq: command not found`, install jq and restart your terminal.
- If Bash reports carriage-return errors, save `menu.sh` with LF line endings in VS Code.
- If no food matches, run the script again and try a keyword from the displayed menu.
- If a menu or nutrition lookup fails, check your internet connection and whether Purdue has published the requested data. Some food items do not have nutrition information.

## Roadmap

### Version 1.0 — MVP

- [x] Verify access to the menu data source
- [x] Fetch and display daily menus
- [x] Add meal selection and interactive terminal navigation
- [x] Display available nutritional information
- [x] Implement food search and error handling

### Future Updates — Schedule Quadrant

- [x] Support additional dining courts
- [ ] Compare nutritional values between food items
- [ ] Calculate total nutrition for selected meals
- [ ] Save favorite foods
- [ ] Export nutrition data to CSV

## Author

CS193 final project — [GitHub profile](https://github.com/simparya)
