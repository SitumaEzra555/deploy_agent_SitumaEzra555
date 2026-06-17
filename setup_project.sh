#!/bin/bash

echo "Enter project name:"
read project_name

PROJECT_DIR="attendance_tracker_$project_name"
ARCHIVE_NAME="${PROJECT_DIR}_archive.tar.gz"
cleanup() {
    echo ""
    echo "Script interrupted. Creating archive..."

    if [ -d "$PROJECT_DIR" ]; then
        tar -czf "$ARCHIVE_NAME" "$PROJECT_DIR"
        rm -rf "$PROJECT_DIR"

        echo "Archive created: $ARCHIVE_NAME"
        echo "Incomplete directory removed."
    fi

    exit 1
}

trap cleanup SIGINT
mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

cp attendance_checker.py "$PROJECT_DIR/"
cp assets.csv "$PROJECT_DIR/Helpers/"
cp config.json "$PROJECT_DIR/Helpers/"
cp reports.log "$PROJECT_DIR/reports/"

echo "Do you want to update attendance thresholds? yes/no"
read choice

if [ "$choice" = "yes" ]; then
    echo "Enter warning threshold or press Enter to keep 75:"
    read warning

    echo "Enter failure threshold or press Enter to keep 50:"
    read failure

    warning=${warning:-75}
    failure=${failure:-50}
sed -i "s/\"warning\": 75/\"warning\": $warning/" "$PROJECT_DIR/Helpers/config.json"
sed -i "s/\"failure\": 50/\"failure\": $failure/" "$PROJECT_DIR/Helpers/config.json"

    echo "Thresholds updated successfully."
else
    echo "Default thresholds maintained."
fi
echo "Running health check..."

if python3 --version >/dev/null 2>&1; then
    echo "Python3 is installed."
else
    echo "Warning: Python3 is not installed."
fi

echo "Checking directory structure..."

if [ -f "$PROJECT_DIR/attendance_checker.py" ] && \
   [ -f "$PROJECT_DIR/Helpers/assets.csv" ] && \
   [ -f "$PROJECT_DIR/Helpers/config.json" ] && \
   [ -f "$PROJECT_DIR/reports/reports.log" ]; then

    echo "Directory structure is correct."
else
    echo "Directory structure is incomplete."
fi

echo "Setup completed successfully."
