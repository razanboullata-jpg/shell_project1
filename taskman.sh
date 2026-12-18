#!/bin/bash

data_dir="./data" # will create a variable called data_dir and store in it the folder data
projects_file="$data_dir/projects.txt" # will create a variable called projects_file and store inside it the file projects.txt so it makes it shorter and easier when writing the code
tasks_file="$data_dir/tasks.txt"
counters_file="$data_dir/counters.txt"
activity_file="$data_dir/activity.log"
notification_file="$data_dir/notifications.log"

mkdir -p "$data_dir" # create the data folder if it does not already exist

touch "$projects_file" # create all files if they do not already exist
touch "$tasks_file"
touch "$activity_file"
touch "$notification_file"

if [ ! -f "$counters_file" ] # Create the counters file if it does not exist
then
echo "last_project=0" > "$counters_file"
echo "last_task=0" >> "$counters_file"
fi

if ! grep -q "^last_project=" "$counters_file"; then # Check if the project counter exists
echo "last_project=0" >> "$counters_file"
fi

if ! grep -q "^last_task=" "$counters_file"; then # Check if the task counter exists
echo "last_task=0" >> "$counters_file"
fi

TODAY="${TODAY:-$(date +%F)}" #if Today already has a value it will use that value if it's empty it will use the date from date +%F
#$F gives the date format like this=year-month-day
#=====================================================================================================================================================================
main_menu() {

while true #infinite loop
do
echo ""
echo "================================" #will print these options for the user to choose from
echo " TASK MANAGER"
echo "================================"
echo "1. Manage Projects"
echo "2. Add Task"
echo "3. Update Task"
echo "4. Change Task Status"
echo "5. Delete Task"
echo "6. List Tasks"
echo "7. Search Tasks"
echo "8. Deadline View"
echo "9. Blocked Tasks Report"
echo "10. Project Progress Report"
echo "11. Statistics Summary"
echo "12. Export Completed Tasks"
echo "13. Activity History"
echo "0. Exit"
echo "================================"

read -r -p "Enter your choice: " choice #-r to get input from user and -p to display "enter your choice" before user enters their choice
echo ""

case "$choice" in #to check the value stored in choice that the user has entered and run its task
1) manage_projects ;;
2) add_task ;;
3) update_task ;;
4) change_task_status ;;
5) delete_task ;;
6) list_tasks ;;
7) search_tasks ;;
8) deadline_view ;;
9) show_blocked_tasks ;;
10) project_progress_report ;;
11) calculate_statistics ;;
12) export_completed_tasks ;;
13) activity_history ;;
0) echo "Goodbye!"; exit 0 ;; #closes the program successfully
*) echo "Invalid choice. Try again." ;;
esac
done
}
#=====================================================================================================================================================================
manage_projects() { #created a function called manage_projects
while true
do
echo ""
echo "==== MANAGE PROJECTS ====" #will display these options on the screen
echo "1. Add project"
echo "2. List projects"
echo "3. Archive project"
echo "0. Back to main menu"
echo ""

read -r -p "Enter your choice: " choice
echo ""

case "$choice" in
1) add_projects ;; #;; marks the end of each case
2) list_projects ;;
3) archive_projects ;;
0) return ;; # will exit this function and go back to the main menu
*) echo "Invalid choice" ;;
esac
done
}
#=====================================================================================================================================================================
add_projects() {

echo ""
echo "========== ADD PROJECT =========="
echo ""

read -r -p "Enter project name: " proname
read -r -p "Enter owner's name: " owner
echo ""

project_number=$(grep "^last_project=" "$counters_file" | cut -d'=' -f2) #will grep the beginning of the line that starts with last_project in the counters_file
#then it will move to the next command that will separate it in half and take the second part which is the number of the project

project_number=$((project_number + 1)) # will add one to the number of projects because we are adding another one
project_id=$(printf "P%03d" "$project_number") #will print the id number in a spacific format for example (p001)

created_date="$TODAY"
status="Active"

echo "$project_id|$proname|$owner|$created_date|$status" >> "$projects_file" #will print this at the end of projects_file because >> is used to add new text at the end of the file without deleting the old content

last_task=$(grep "^last_task=" "$counters_file" | cut -d'=' -f2) # Save the old task number before replacing the counters file

echo "last_project=$project_number" > "$counters_file" #to replace the old content in the file we use >
echo "last_task=$last_task" >> "$counters_file" #add another line and not replace

echo ""
echo "Project added successfully!"
echo "Project ID: $project_id"
echo ""
}

list_projects() {

echo ""
echo "========== PROJECT LIST =========="
echo ""

if [ ! -s "$projects_file" ] #if projects_file is empty it will tell the user that there's no projects found
then
echo "No projects found."
echo ""
return #will stop the current function and go back to the previous menu which is manage_projects
fi

while IFS='|' read -r project_id project_name project_owner created_date status # will keep reading the lines until there is not lines to read and IFS='|' it Defines the separator
do
echo "Project ID = $project_id"
echo "Project name = $project_name"
echo "Project owner = $project_owner"
echo "Created date = $created_date"
echo "Status = $status"
echo "================================="
echo ""

done < "$projects_file" #very very important (means it will read the input from file named projects_file)
}

archive_projects() {
echo ""
echo "========== ARCHIVE PROJECT =========="
echo ""

read -r -p "Enter project ID: " archive_id
echo ""

temp_file="$projects_file.tmp" #creates a variable that stores the path of a temporary file
> "$temp_file" #we use a temp _file to update the project information without directly editing the original file

found=0 #means we haven't found the project yet
already_archived=0

while IFS='|' read -r project_id proname owner created_date status
do

if [ "$project_id" = "$archive_id" ] #it will check whether the ID of the project matches the ID of the project the user wants to archive
then
found=1 #means we found the project

if [ "$status" = "Archived" ]
then
already_archived=1
else
status="Archived"
fi
fi

echo "$project_id|$proname|$owner|$created_date|$status" >> "$temp_file" #it writes the project's information into the temporary file, but changes its status to archived
done < "$projects_file"

echo ""

if [ "$found" -eq 1 ] # check whether the project is found
then
if [ "$already_archived" -eq 1 ]
then
echo "Project is already archived."
else
mv "$temp_file" "$projects_file" #mv means move (it will replace the original projects file with the temporary file)
echo "Project archived successfully!"
fi
else
echo "Project not found."
fi

rm -f "$temp_file" #to delete the temporary file stored in the variable temp_file
echo ""
}
#=====================================================================================================================================================================
add_task(){
echo ""
echo "========== ADD TASK =========="
echo ""

# Check if there are any projects
if [ ! -s "$projects_file" ] # -s checks whether the file contains data
then
echo "There are no projects available."
echo "Please add a project first, then come back to add a task."
echo "Returning to the main menu..."
return
fi

# Choose an active project
while true
do
read -r -p "Enter project ID: " project_id #we put it in a loop because if the user entered a wrong ID the program will tell him to reenter the right ID for the project
found=0 #will give zero if we haven't found the project yet

while IFS="|" read -r id name owner created status #this will read one line at a time in projects.txt file
#IFS="|" this will separate the line whenever it sees a |
do
if [ "$id" = "$project_id" ] && [ "$status" = "Active" ] #will check two conditions if the user entered an ID that is equal to a ID in the file and whether stattus is active
then
found=1 #if both of them are right means we found the correct active project
break # will stop the loop
fi
done < "$projects_file" #loop reads the projects from projects.txt file

if [ "$found" -eq 1 ] # will check id found will get out of the loop
then
break
else # if didnt found will tell you to try again
echo "Project not found or archived. Try again."
fi
done

#to enter task title
while true #keep asking until the title is right
do
read -r -p "Enter task title: " title

if [ -z "$title" ] || [[ "$title" == *"|"* ]] #-z will check if the title is empty and checks if the title contains | (* used if any characters appear before or after the pipe)
then
echo "Title cannot be empty or contain |."
else
break # get out of the loop and the title is correct
fi
done

#to enter priority
while true
do
read -r -p "Enter priority (High/Medium/Low): " priority

case "$priority" in
High|high) priority="High";
break ;; # will stop the loop
Medium|medium) priority="Medium";
break ;;
Low|low) priority="Low";
break ;;
*) echo "Invalid priority. Try again." ;;
esac
done

#to enter due date
while true
do
read -r -p "Enter due date (YYYY-MM-DD): " due_date

if date -d "$due_date" >/dev/null 2>&1 &&
[ "$(date -d "$due_date" +%F)" = "$due_date" ] &&
[[ "$due_date" > "$TODAY" || "$due_date" = "$TODAY" ]]
then
break
else
echo "Invalid date or date is in the past."
fi
done

#to enter category
while true
do
read -r -p "Enter category (one word): " category

if [[ "$category" =~ ^[a-zA-Z]+$ ]]
then
break
else
echo "Category must contain letters only."
fi
done

#to enter dependencies
while true
do
read -r -p "Enter dependencies (task IDs separated by commas, or -): " depends

valid=1

if [ "$depends" != "-" ]
then
for dep in $(echo "$depends" | tr ',' ' ')
do
if ! grep -q "^$dep|" "$tasks_file"
then
valid=0
break
fi
done
fi

if [ "$valid" -eq 1 ] && [ -n "$depends" ]
then
break
else
echo "One or more dependency IDs do not exist. Try again."
fi
done

# recurrence means the task will repeat after a certain period of time
while true
do
read -r -p "Enter recurrence (none/daily/weekly/monthly): " recurrence

case "$recurrence" in
none|None) recurrence="none";
break ;;
daily|Daily) recurrence="daily";
break ;;
weekly|Weekly) recurrence="weekly";
break ;;
monthly|Monthly) recurrence="monthly";
break ;;
*) echo "Invalid recurrence. Try again." ;;
esac
done

# ID for the task
last_task=$(grep "^last_task=" "$counters_file" | cut -d'=' -f2)
last_project=$(grep "^last_project=" "$counters_file" | cut -d'=' -f2)

last_task=$((last_task + 1))
task_id=$(printf "T%03d" "$last_task")

created_date="$TODAY"
status="Pending"
completed_date="-"

#now we will save the task in the tasks.txt file
echo "$task_id|$project_id|$title|$priority|$status|$due_date|$category|$depends|$recurrence|$created_date|$completed_date" >> "$tasks_file"

# update counters
echo "last_project=$last_project" > "$counters_file"
echo "last_task=$last_task" >> "$counters_file"

# Record activity
echo "[$(date '+%F %T')] ADD_TASK $task_id - $title" >> "$activity_file"

echo ""
echo "Task added successfully!!!!"
echo "Task ID: $task_id"
echo ""
}
#=====================================================================================================================================================================
update_task(){
echo ""
echo "========== UPDATE TASK =========="
echo ""

# Check if there are any projects
if [ ! -s "$projects_file" ]
then
echo "There are no projects available."
echo "You cannot update a task because no projects exist."
echo ""
return
fi

# Check if there are any tasks
if [ ! -s "$tasks_file" ]
then
echo "There are no tasks available to update."
echo ""
return
fi

read -r -p "Enter task ID: " task_id # ask for the task ID
echo ""

# Check if the task ID has the correct format
if ! [[ "$task_id" =~ ^T[0-9]{3}$ ]]
then
echo "Invalid task ID."
echo ""
return
fi

task_line=$(grep "^$task_id|" "$tasks_file") # will check if the task exists

if [ -z "$task_line" ] # -z will check if the variable is empty
then
echo "Task not found." # if empty the task will not be found
echo ""
return #will go back to the main menu
fi

# will read the task information and
IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date <<< "$task_line" # <<< will pass the contents int the task line

if [ "$status" = "Completed" ] # if the task completed it cannot be updated
then
echo "Completed tasks cannot be updated."
echo ""
return
fi

echo "Current title: $title" # this will display the current information to the user so user can change them
echo "Current priority: $priority"
echo "Current due date: $due_date"
echo "Current category: $category"
echo ""

read -r -p "Enter new title (press (enetr) to keep current title): " new_title

if [ -n "$new_title" ] #will check if the user entered the new title
then
if [[ "$new_title" == *"|"* ]] # we also check if the title contains | because the character separates the fields
then
echo "Title cannot contain |"
echo ""
return
fi

title="$new_title" # will change the old title to the new one
fi

read -r -p "Enter new priority (High/Medium/Low): " new_priority # will ask the useer for the new priority

if [ -n "$new_priority" ] # will check if the variable contains something
then
case "${new_priority,,}" in #( ${...,,} this will convert upper case letters into lower case letters)
high) priority="High" ;;
medium) priority="Medium" ;;
low) priority="Low" ;;
*) echo "Invalid priority."
echo ""
return #will return to the main menu if invaled priority was entered
;;
esac
fi

read -r -p "Enter new due date (YYYY-MM-DD): " new_due # will ask the user for the new due

if [ -n "$new_due" ] # will chech if the user entered a new due
then
if ! [[ "$new_due" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] ||
[ "$(date -d "$new_due" +%F 2>/dev/null)" != "$new_due" ] # this will check if the date is a real date and if its a valid one
then
echo "Invalid date."
echo ""
return
fi

# Check that the new due date is not before TODAY
if [[ "$new_due" < "$TODAY" ]]
then
echo "Due date cannot be earlier than today."
echo ""
return
fi

due_date="$new_due" #if everything is right the new due will be placed in the old due place
fi

read -r -p "Enter new category: " new_category # ask for the new category

if [ -n "$new_category" ]
then
if ! [[ "$new_category" =~ ^[A-Za-z]+$ ]] # will check if the new category contains only letters (no numbers and no two words )
then
echo "Category must contain letters only."
echo ""
return
fi
category="$new_category"
fi

# Create a temporary file inside the data folder
temp_file="$data_dir/tasks.tmp.$$"

if ! : > "$temp_file"
then
echo "Error: Could not create temporary file."
echo ""
return
fi

while IFS= read -r line # this will read the task_file line by line
do
current_id=$(echo "$line" | cut -d'|' -f1) #will extract the first field which is the task ID from each line

if [ "$current_id" = "$task_id" ]; then #then we will check if the current ID equals the ID that the user entered and wnats to update
echo "$id|$project_id|$title|$priority|$status|$due_date|$category|$depends_on|$recurrence|$created_date|$completed_date" >> "$temp_file" #if it's the same one we write all the updated info into the temp file
else
echo "$line" >> "$temp_file" #if another ID task we will copy the original line into the temp file
fi
done < "$tasks_file"

if ! mv "$temp_file" "$tasks_file"
then
echo "Error: Could not update the tasks file."
rm -f "$temp_file"
echo ""
return
fi

# record the update in the activity log
echo "[$(date '+%F %T')] UPDATE $task_id - Task information updated" >> "$activity_file"

echo ""
echo "Task updated successfully!!!"
echo ""
}
#=====================================================================================================================================================================
change_task_status(){
echo ""
echo "========== CHANGE TASK STATUS =========="
echo ""

# Check if there are any projects
if [ ! -s "$projects_file" ]
then
echo "There are no projects available."
echo "Please add a project first."
echo "You cannot change task status without a project."
echo "Returning to the main menu..."
echo ""
return
fi

# Check if there are any tasks
if [ ! -s "$tasks_file" ]
then
echo "There are no tasks available."
echo "Please add a task first."
echo "You cannot change task status because no tasks exist."
echo "Returning to the main menu..."
echo ""
return
fi

read -r -p "Enter task ID: " task_id #ask user to enter the task ID
echo ""

task_line=$(grep "^$task_id|" "$tasks_file") #will grep the line that matches with the task ID that the user entered from tasks_file

if [ -z "$task_line" ] #will check if its empty or not
then
echo "Task not found."
echo ""
return
fi

IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date <<< "$task_line" #will be reading the info stored in task_line
#internal field separator will tell bash what character to use as the separator which in our case is |
echo "Current status: $status" #will tell the user the currect state of the task
echo ""

if [ "$status" = "Completed" ] #if thre task is completed there is no need to change it's stat
then
echo "This task is already completed."
echo ""
return # will stop the function and go back to menu
fi

# Check if the task is already in the correct status
while true
do
read -r -p "Enter new status (Pending/In Progress/Completed): " new_status #reads new status from user

case "${new_status,,}" in #will enter status in a lowercase letters
pending) new_status="Pending" # new satus will be the same as the user entered
break;; #to stop the loop
"in progress") new_status="In-Progress"
break;;
completed) new_status="Completed"
break;;
*) echo "Invalid status. Try again.";;
esac
done

# Check if the status moves forward only
if [ "$status" = "Pending" ] && [ "$new_status" = "Completed" ]
then
echo "A task must be In-Progress before it can be Completed."
echo "Please change the status to In-Progress first."
echo ""
return
fi

if [ "$status" = "In-Progress" ] && [ "$new_status" = "Pending" ]
then
echo "Task status cannot move backwards."
echo ""
return
fi

if [ "$status" = "$new_status" ]
then
echo "The task already has this status."
echo ""
return
fi

# Check dependencies before completing the task
if [ "$new_status" = "Completed" ] && [ "$depends_on" != "-" ]
then

blocked=0

for dep in $(echo "$depends_on" | tr ',' ' ')
do

dep_line=$(grep "^$dep|" "$tasks_file")

if [ -z "$dep_line" ]
then
echo "Dependency $dep was not found."
blocked=1
continue
fi

IFS='|' read -r dep_id dep_project dep_title dep_priority dep_status dep_due dep_category dep_depends dep_recurrence dep_created dep_completed <<< "$dep_line"

if [ "$dep_status" != "Completed" ]
then
echo "Task $dep is blocking this task. Current status: $dep_status"
blocked=1
fi

done

if [ "$blocked" -eq 1 ]
then
echo ""
echo "Cannot complete this task because some dependencies are not completed."
echo ""
return
fi

fi

if [ "$new_status" = "Completed" ] # if new_status is completed it will saves today's date
then
completed_date="$TODAY"
else
completed_date="-" # if not the date will be - until the user completes the task
fi

# recurrence means the task will repeat after a certain period of time
# calculate the next due date if the task is recurring
if [ "$new_status" = "Completed" ] && [ "$recurrence" != "none" ]
then

case "$recurrence" in

daily)
next_due_date=$(date -d "$due_date +1 day" +%F)
;;

weekly)
next_due_date=$(date -d "$due_date +7 days" +%F)
;;

monthly)

# Find the first day of the next month
first_next_month=$(date -d "$(date -d "$due_date" +%Y-%m-01) +1 month" +%F)

# Find the last day of the next month
last_day=$(date -d "$first_next_month +1 month -1 day" +%d)

# Get the original day of the month
due_day=$(date -d "$due_date" +%d)

# Keep the same day if possible, otherwise use the last day
due_day_num=$((10#$due_day))
last_day_num=$((10#$last_day))

if [ "$due_day_num" -gt "$last_day_num" ]
then
next_due_date="${first_next_month%??}$last_day"
else
next_due_date=$(date -d "$first_next_month +$((due_day_num - 1)) days" +%F)
fi
;;

esac

fi

#temp_file="$data_dir/temp.txt" > "$temp_file" #created a temp file and it is inside the data folder because we want to update one task without deleting other tasks
#we will write all tasks into the temp file but change the info of only the task selected by the user

temp_file="$data_dir/temp.txt"
: > "$temp_file"

while IFS= read -r line #will read all the lines in tasks_file
do
current_id=$(echo "$line" | cut -d'|' -f1) # will save the first field in the line which is the ID of the task

if [ "$current_id" = "$task_id" ] #if the current ID does match the ID entered by the user
then
echo "$id|$project_id|$title|$priority|$new_status|$due_date|$category|$depends_on|$recurrence|$created_date|$completed_date" >> "$temp_file" #we write everyhting the same but change the status and put the new status gthat was entered by the user in
else
echo "$line" >> "$temp_file" #else we will pass the line that holds the task info untouched into the temp file
fi
done < "$tasks_file"

# Create a new task if the completed task is recurring
if [ "$new_status" = "Completed" ] && [ "$recurrence" != "none" ]
then

# ID for the new recurring task
last_task=$(grep -i "^last_task=" "$counters_file" | cut -d'=' -f2)

last_task=${last_task:-0}

last_task=$((last_task + 1))

new_task_id=$(printf "T%03d" "$last_task")

new_task_status="Pending"
new_created_date="$TODAY"
new_completed_date="-"
new_depends="-"

# Add the new recurring task to the temporary file
echo "$new_task_id|$project_id|$title|$priority|$new_task_status|$next_due_date|$category|$new_depends|$recurrence|$new_created_date|$new_completed_date" >> "$temp_file"

fi

mv "$temp_file" "$tasks_file" #this will replace the original file with the updated temp file
#now task.txt contains the new status

# Update counters if a recurring task was created
if [ "$new_status" = "Completed" ] && [ "$recurrence" != "none" ]
then

counter_temp="$data_dir/counters_temp.txt"
: > "$counter_temp"

task_counter_found=0

while IFS= read -r counter_line
do
case "$counter_line" in
last_task=*|LAST_TASK=*)
echo "last_task=$last_task" >> "$counter_temp"
task_counter_found=1
;;
*)
echo "$counter_line" >> "$counter_temp"
;;
esac
done < "$counters_file"

if [ "$task_counter_found" -eq 0 ]
then
echo "last_task=$last_task" >> "$counter_temp"
fi

mv "$counter_temp" "$counters_file"

fi

# Record activity
log_time=$(date '+%F %T')

echo "[$log_time] STATUS $task_id - $status -> $new_status" >> "$activity_file"

# Record the creation of the new recurring task
if [ "$new_status" = "Completed" ] && [ "$recurrence" != "none" ]
then
echo "[$log_time] RECUR $new_task_id - created from $task_id, due $next_due_date" >> "$activity_file"
fi

echo ""
echo "Task status changed successfully!!!!!!!!!!!"
echo "New status: $new_status"

if [ "$new_status" = "Completed" ] && [ "$recurrence" != "none" ]
then
echo ""
echo "A new recurring task was created successfully!"
echo "New Task ID: $new_task_id"
echo "Next Due Date: $next_due_date"
fi

echo ""
}

#=====================================================================================================================================================================
delete_task(){
echo ""
echo "========== DELETE TASK =========="
echo ""

# Check if there are any projects
if [ ! -s "$projects_file" ]
then
echo "There are no projects available."
echo "Please add a project first."
echo "You cannot delete a task because there is no project."
echo "Returning to the main menu..."
echo ""
return
fi

# Check if there are any tasks
if [ ! -s "$tasks_file" ]
then
echo "There are no tasks available."
echo "You cannot delete a task because no tasks have been added."
echo "Please add a task first."
echo "Returning to the main menu..."
echo ""
return
fi

read -r -p "Enter task ID: " task_id

if ! [[ "$task_id" =~ ^T[0-9]{3}$ ]] #if taskID doesn't start with a T and end with a number of a 3 digits if will enter the if statment and print invalid id
then
echo "Invalid task ID."
return
fi

if ! grep -q "^$task_id|" "$tasks_file" # will check if the task exists
then
echo "Task not found"
return
fi

task_line=$(grep "^$task_id|" "$tasks_file") # to get the task line
task_title=$(echo "$task_line" | cut -d'|' -f3) # to get the task title

echo "Task: $task_title"

#now we have to check if the task we want to delete has another task that depends on it if so we cant delete it
dependent_tasks=""

while IFS='|' read -r id project title priority status due category depends recurrence created completed
do
if [ "$id" != "$task_id" ] #will check if the task we are currently reading is not the task we want to delete because we want to check whether other tasks depend on the task thhat the user selected
then
case ",$depends," in
*,"$task_id,"*) dependent_tasks="$dependent_tasks $id" ;;
esac
fi
done < "$tasks_file"

if [ -n "$dependent_tasks" ] #-n checks whether a string is not empty
then
echo "Cannot delete this task. Other tasks depend on it."
echo "The following tasks depend on $task_id:"
for dependent_id in $dependent_tasks
do
echo "$dependent_id"
done
echo "Please resolve the dependencies before deleting this task."
echo ""
return
fi

echo ""
echo "Are you sure you want to delete $task_title? (y/N)"
read -r answer

if [ "$answer" != "y" ] && [ "$answer" != "Y" ]
then
echo "Deletion cancelled."
echo ""
return
fi

temp_file="$data_dir/tasks.tmp.$$"
: > "$temp_file" #we need a temporary file because we want to remove one task without deleting the other tasks

while IFS= read -r line #will reads the tasks file line by line
do
if [[ "$line" != "$task_id|"* ]] #checks whether the current line does not start with the task ID followed by |
then
echo "$line" >> "$temp_file" # >> will appends the line to the temporary file
fi
done < "$tasks_file"

# Check if the temporary file was created successfully
if [ ! -f "$temp_file" ]
then
echo "Error: Could not create temporary file."
return
fi

mv "$temp_file" "$tasks_file" #it will moves the temporary file to the original tasks file location

if [ $? -ne 0 ]
then
echo "Error: Could not update tasks file."
rm -f "$temp_file"
echo "Task was not deleted."
echo ""
return
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] DELETE $task_id - \"$task_title\"" >> "$activity_file" #will insert the update in activity file

echo ""
echo "Task deleted successfully!!!!!!!!!!!!!!!!"
echo ""
}
#=====================================================================================================================================================================
# List tasks in aligned columns, sorted by priority then due date
list_tasks() 
{
    echo ""
    echo "========== LIST TASKS =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    IFS= read -r -p "Filter by project ID (press Enter for all): " filter_project
    while true
    do
        IFS= read -r -p "Filter by status (Pending/In-Progress/Completed, or Enter for all): " filter_status
        if [ -z "$filter_status" ]
        then
            break
        fi
        # Convert input to lowercase
        filter_status_lower=$(echo "$filter_status" | tr '[A-Z]' '[a-z]')
        case "$filter_status_lower" in
            pending) filter_status="Pending"
                break ;;
            "in-progress"|"in progress") filter_status="In-Progress"
                break ;;
            completed) filter_status="Completed"
                break ;;
            *) echo "Invalid status. Try again." ;;
        esac
    done
    temp_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        if [ -n "$filter_project" ] && [ "$project_id" != "$filter_project" ]
        then
            continue
        fi
        if [ -n "$filter_status" ] && [ "$status" != "$filter_status" ]
        then
            continue
        fi
        # Rank priority so sort puts High , Medium , Low
        case "$priority" in
            High) prio_rank=1 ;;
            Medium) prio_rank=2 ;;
            Low) prio_rank=3 ;;
            *) prio_rank=4 ;;
        esac
        # Check if task is blocked
        display_title="$title"
        if [ "$status" != "Completed" ] && [ "$depends_on" != "-" ] && [ -n "$depends_on" ]
        then
            for dep in $(echo "$depends_on" | tr ',' ' ')
            do
                dep_status=$(grep "^$dep|" "$tasks_file" | cut -d'|' -f5)
                if [ "$dep_status" != "Completed" ]
                then
                    display_title="$title [BLOCKED]"
                    break
                fi
            done
        fi
        echo "$prio_rank|$due_date|$id|$project_id|$priority|$status|$category|$display_title" >> "$temp_file"
    done < "$tasks_file"
    if [ ! -s "$temp_file" ]
    then
        echo ""
        echo "No tasks match your filters."
        rm -f "$temp_file"
        echo ""
        return
    fi
    echo ""
    printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "ID" "PROJ" "PRIO" "STATUS" "DUE DATE" "CATEGORY" "TITLE"
    echo "--------------------------------------------------------------------------------"
    sort "$temp_file" | while IFS='|' read -r prio_rank due_date id project_id priority status category display_title
    do
        printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "$id" "$project_id" "$priority" "$status" "$due_date" "$category" "$display_title"
    done
    rm -f "$temp_file"
    echo ""
}
#=====================================================================================================================================================================
# Search tasks by keyword in title (case-insensitive), category, or priority
search_tasks() 
{
    echo ""
    echo "========== SEARCH TASKS =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    while true
    do
        echo "1. Search by keyword in title"
        echo "2. Search by category"
        echo "3. Search by priority"
        echo "0. Back to main menu"
        echo ""
        IFS= read -r -p "Enter your choice: " search_type
        echo ""
        case "$search_type" in
            1|2|3) break ;;
            0) return ;;
            *) echo "Invalid choice. Try again."
                echo "" ;;
        esac
    done
    case "$search_type" in
        1)
            while true
            do
                IFS= read -r -p "Enter keyword: " keyword
                if [ -z "$keyword" ]
                then
                    echo "Keyword cannot be empty. Try again."
                else
                    keyword_lower=$(echo "$keyword" | tr '[A-Z]' '[a-z]')
                    break
                fi
            done
            ;;
        2)
            while true
            do
                IFS= read -r -p "Enter category (one word): " search_category
                if [ -n "$search_category" ] && echo "$search_category" | grep '^[A-Za-z][A-Za-z]*$' > /dev/null
                then
                    search_category_lower=$(echo "$search_category" | tr '[A-Z]' '[a-z]')
                    break
                else
                    echo "Category must contain letters only. Try again."
                fi
            done
            ;;
        3)
            while true
            do
                IFS= read -r -p "Enter priority (High/Medium/Low): " search_priority
                search_priority_lower=$(echo "$search_priority" | tr '[A-Z]' '[a-z]')
                case "$search_priority_lower" in
                    high) search_priority="High"
                        break ;;
                    medium) search_priority="Medium"
                        break ;;
                    low) search_priority="Low"
                        break ;;
                    *) echo "Invalid priority. Try again." ;;
                esac
            done
            ;;
    esac
    count=0
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        match=0
        case "$search_type" in
            1)
                title_lower=$(echo "$title" | tr '[A-Z]' '[a-z]')
                case "$title_lower" in
                    *"$keyword_lower"*) match=1 ;;
                esac
                ;;
            2)
                category_lower=$(echo "$category" | tr '[A-Z]' '[a-z]')
                if [ "$category_lower" = "$search_category_lower" ]
                then
                    match=1
                fi
                ;;
            3)
                if [ "$priority" = "$search_priority" ]
                then
                    match=1
                fi
                ;;
        esac
        if [ "$match" -eq 1 ]
        then
            # Check if task is blocked
            display_title="$title"
            if [ "$status" != "Completed" ] && [ "$depends_on" != "-" ] && [ -n "$depends_on" ]
            then
                for dep in $(echo "$depends_on" | tr ',' ' ')
                do
                    dep_status=$(grep "^$dep|" "$tasks_file" | cut -d'|' -f5)
                    if [ "$dep_status" != "Completed" ]
                    then
                        display_title="$title [BLOCKED]"
                        break
                    fi
                done
            fi
            if [ "$count" -eq 0 ]
            then
                echo ""
                printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "ID" "PROJ" "PRIO" "STATUS" "DUE DATE" "CATEGORY" "TITLE"
                echo "--------------------------------------------------------------------------------"
            fi
            printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "$id" "$project_id" "$priority" "$status" "$due_date" "$category" "$display_title"
            count=$((count + 1))
        fi
    done < "$tasks_file"
    if [ "$count" -eq 0 ]
    then
        echo ""
        echo "No matching tasks found."
    else
        echo "--------------------------------------------------------------------------------"
        echo "Total matching tasks: $count"
    fi
    echo ""
}
#=====================================================================================================================================================================
# Display non-completed tasks grouped into Overdue, Due Today, and Due in the Next 7 Days
deadline_view() 
{
    echo ""
    echo "========== DEADLINE VIEW =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    today_epoch=$(date -d "$TODAY" +%s)
    overdue_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    today_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    week_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        if [ "$status" = "Completed" ]
        then
            continue
        fi
        due_epoch=$(date -d "$due_date" +%s)
        diff_days=$(( (due_epoch - today_epoch) / 86400 ))
        # Check if task is blocked
        display_title="$title"
        if [ "$depends_on" != "-" ] && [ -n "$depends_on" ]
        then
            for dep in $(echo "$depends_on" | tr ',' ' ')
            do
                dep_status=$(grep "^$dep|" "$tasks_file" | cut -d'|' -f5)
                if [ "$dep_status" != "Completed" ]
                then
                    display_title="$title [BLOCKED]"
                    break
                fi
            done
        fi
        if [ "$diff_days" -lt 0 ]
        then
            days_overdue=$((0 - diff_days))
            echo "$due_date|$id|$project_id|$priority|$status|$category|$display_title|$days_overdue" >> "$overdue_file"
        elif [ "$diff_days" -eq 0 ]
        then
            echo "$due_date|$id|$project_id|$priority|$status|$category|$display_title|0" >> "$today_file"
        elif [ "$diff_days" -le 7 ]
        then
            echo "$due_date|$id|$project_id|$priority|$status|$category|$display_title|$diff_days" >> "$week_file"
        fi
    done < "$tasks_file"
    echo "--- Overdue ---"
    if [ -s "$overdue_file" ]
    then
        printf "%-6s %-6s %-8s %-12s %-11s %-10s %-10s %s\n" "ID" "PROJ" "PRIO" "STATUS" "DUE DATE" "CATEGORY" "OVERDUE" "TITLE"
        echo "--------------------------------------------------------------------------------------------"
        sort "$overdue_file" | while IFS='|' read -r due_date id project_id priority status category display_title days_overdue
        do
            printf "%-6s %-6s %-8s %-12s %-11s %-10s %-10s %s\n" "$id" "$project_id" "$priority" "$status" "$due_date" "$category" "${days_overdue}d" "$display_title"
        done
    else
        echo "None."
    fi
    echo ""
    echo "--- Due Today ---"
    if [ -s "$today_file" ]
    then
        printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "ID" "PROJ" "PRIO" "STATUS" "DUE DATE" "CATEGORY" "TITLE"
        echo "--------------------------------------------------------------------------------"
        sort "$today_file" | while IFS='|' read -r due_date id project_id priority status category display_title days_left
        do
            printf "%-6s %-6s %-8s %-12s %-11s %-10s %s\n" "$id" "$project_id" "$priority" "$status" "$due_date" "$category" "$display_title"
        done
    else
        echo "None."
    fi
    echo ""
    echo "--- Due in the Next 7 Days ---"
    if [ -s "$week_file" ]
    then
        printf "%-6s %-6s %-8s %-12s %-11s %-10s %-10s %s\n" "ID" "PROJ" "PRIO" "STATUS" "DUE DATE" "CATEGORY" "DAYS LEFT" "TITLE"
        echo "--------------------------------------------------------------------------------------------"
        sort "$week_file" | while IFS='|' read -r due_date id project_id priority status category display_title days_left
        do
            printf "%-6s %-6s %-8s %-12s %-11s %-10s %-10s %s\n" "$id" "$project_id" "$priority" "$status" "$due_date" "$category" "${days_left}d" "$display_title"
        done
    else
        echo "None."
    fi
    rm -f "$overdue_file" "$today_file" "$week_file"
    echo ""
}
#=====================================================================================================================================================================
# Display every blocked task along with the dependencies blocking it and their current status
show_blocked_tasks() 
{
    echo ""
    echo "========== BLOCKED TASKS REPORT =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    blocked_count=0
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        if [ "$status" = "Completed" ] || [ "$depends_on" = "-" ] || [ -z "$depends_on" ]
        then
            continue
        fi
        blocking_list=""
        for dep in $(echo "$depends_on" | tr ',' ' ')
        do
            dep_line=$(grep "^$dep|" "$tasks_file")
            if [ -n "$dep_line" ]
            then
                dep_status=$(echo "$dep_line" | cut -d'|' -f5)
                if [ "$dep_status" != "Completed" ]
                then
                    if [ -z "$blocking_list" ]
                    then
                        blocking_list="$dep ($dep_status)"
                    else
                        blocking_list="$blocking_list, $dep ($dep_status)"
                    fi
                fi
            else
                if [ -z "$blocking_list" ]
                then
                    blocking_list="$dep (Not Found)"
                else
                    blocking_list="$blocking_list, $dep (Not Found)"
                fi
            fi
        done
        if [ -n "$blocking_list" ]
        then
            blocked_count=$((blocked_count + 1))
            printf "%-6s %-6s %-12s %s\n" "$id" "$project_id" "$status" "$title"
            echo "       Blocked by: $blocking_list"
            echo "--------------------------------------------------------------------------------"
        fi
    done < "$tasks_file"
    if [ "$blocked_count" -eq 0 ]
    then
        echo "No blocked tasks found."
    else
        echo "Total blocked tasks: $blocked_count"
    fi
    echo ""
}
#=====================================================================================================================================================================
# Display task counts, completion percentage, 10-char progress bar, and overdue count per project
project_progress_report() 
{
    echo ""
    echo "============= Project Progress Report ($TODAY) ============="
    echo ""
    if [ ! -s "$projects_file" ]
    then
        echo "No projects found."
        echo ""
        return
    fi
    today_epoch=$(date -d "$TODAY" +%s)
    while IFS='|' read -r project_id project_name project_owner project_created project_status
    do
        total_tasks=0
        pending_count=0
        in_progress_count=0
        completed_count=0
        overdue_count=0
        while IFS='|' read -r id task_project_id title priority status due_date category depends_on recurrence created_date completed_date
        do
            if [ "$task_project_id" = "$project_id" ]
            then
                total_tasks=$((total_tasks + 1))
                case "$status" in
                    Pending) pending_count=$((pending_count + 1)) ;;
                    In-Progress) in_progress_count=$((in_progress_count + 1)) ;;
                    Completed) completed_count=$((completed_count + 1)) ;;
                esac
                if [ "$status" != "Completed" ] && [ -n "$due_date" ]
                then
                    due_epoch=$(date -d "$due_date" +%s)
                    if [ "$due_epoch" -lt "$today_epoch" ]
                    then
                        overdue_count=$((overdue_count + 1))
                    fi
                fi
            fi
        done < "$tasks_file"
        if [ "$total_tasks" -gt 0 ]
        then
            percent=$(( (completed_count * 100) / total_tasks ))
        else
            percent=0
        fi
        filled=$((percent / 10))
        bar=""
        for i in 1 2 3 4 5 6 7 8 9 10
        do
            if [ "$i" -le "$filled" ]
            then
                bar="${bar}#"
            else
                bar="${bar} "
            fi
        done
        printf "%-5s %-22s [%s] %3d%% %d/%d done (Pending %d, In-Progress %d) Overdue: %d\n" "$project_id" "$project_name" "$bar" "$percent" "$completed_count" "$total_tasks" "$pending_count" "$in_progress_count" "$overdue_count"
    done < "$projects_file"
    echo ""
}
#=====================================================================================================================================================================
# Display summary statistics: totals by status, priority, category, completion %, last 7 days, and on-time vs late
calculate_statistics() 
{
    echo ""
    echo "========== STATISTICS SUMMARY ($TODAY) =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    total_tasks=0
    pending_count=0
    in_progress_count=0
    completed_count=0
    high_count=0
    medium_count=0
    low_count=0
    completed_last_7=0
    on_time_count=0
    late_count=0
    today_epoch=$(date -d "$TODAY" +%s)
    week_ago_epoch=$((today_epoch - 6 * 86400))
    categories_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        total_tasks=$((total_tasks + 1))
        case "$status" in
            Pending) pending_count=$((pending_count + 1)) ;;
            In-Progress) in_progress_count=$((in_progress_count + 1)) ;;
            Completed) completed_count=$((completed_count + 1)) ;;
        esac
        case "$priority" in
            High) high_count=$((high_count + 1)) ;;
            Medium) medium_count=$((medium_count + 1)) ;;
            Low) low_count=$((low_count + 1)) ;;
        esac
        echo "$category" >> "$categories_file"
        if [ "$status" = "Completed" ] && [ -n "$completed_date" ] && [ "$completed_date" != "-" ]
        then
            comp_epoch=$(date -d "$completed_date" +%s)
            due_epoch=$(date -d "$due_date" +%s)
            if [ "$comp_epoch" -ge "$week_ago_epoch" ] && [ "$comp_epoch" -le "$today_epoch" ]
            then
                completed_last_7=$((completed_last_7 + 1))
            fi
            if [ "$comp_epoch" -le "$due_epoch" ]
            then
                on_time_count=$((on_time_count + 1))
            else
                late_count=$((late_count + 1))
            fi
        fi
    done < "$tasks_file"
    if [ "$total_tasks" -gt 0 ]
    then
        overall_percent=$(( (completed_count * 100) / total_tasks ))
    else
        overall_percent=0
    fi
    echo "Total tasks: $total_tasks"
    echo "Overall completion: ${overall_percent}% ($completed_count/$total_tasks)"
    echo ""
    echo "--- By Status ---"
    printf "%-15s %d\n" "Pending:" "$pending_count"
    printf "%-15s %d\n" "In-Progress:" "$in_progress_count"
    printf "%-15s %d\n" "Completed:" "$completed_count"
    echo ""
    echo "--- By Priority ---"
    printf "%-15s %d\n" "High:" "$high_count"
    printf "%-15s %d\n" "Medium:" "$medium_count"
    printf "%-15s %d\n" "Low:" "$low_count"
    echo ""
    echo "--- By Category ---"
    sort "$categories_file" | uniq -c | while read -r cat_count cat_name
    do
        printf "%-15s %d\n" "${cat_name}:" "$cat_count"
    done
    echo ""
    echo "--- Completion Performance ---"
    printf "%-28s %d\n" "Completed in last 7 days:" "$completed_last_7"
    printf "%-28s %d\n" "Completed on time:" "$on_time_count"
    printf "%-28s %d\n" "Completed late:" "$late_count"
    echo ""
    rm -f "$categories_file"
}
#=====================================================================================================================================================================
# Export all completed tasks (or those of one project) to completed_YYYY-MM-DD.txt sorted by completion date
export_completed_tasks() 
{
    echo ""
    echo "========== EXPORT COMPLETED TASKS =========="
    echo ""
    if [ ! -s "$tasks_file" ]
    then
        echo "No tasks found."
        echo ""
        return
    fi
    while true
    do
        IFS= read -r -p "Enter project ID to export (press Enter for all projects): " filter_project
        if [ -z "$filter_project" ]
        then
            break
        fi
        found=0
        while IFS='|' read -r pid pname powner pcreated pstatus
        do
            if [ "$pid" = "$filter_project" ]
            then
                found=1
                break
            fi
        done < "$projects_file"
        if [ "$found" -eq 1 ]
        then
            break
        else
            echo "Project not found. Try again."
        fi
    done
    export_file="$data_dir/completed_${TODAY}.txt"
    if [ -f "$export_file" ]
    then
        IFS= read -r -p "File $export_file already exists. Overwrite? (y/N): " answer
        if [ "$answer" != "y" ] && [ "$answer" != "Y" ]
        then
            echo "Export cancelled."
            echo ""
            return
        fi
    fi
    temp_file=$(mktemp "$data_dir/.tmp.XXXXXX")
    export_temp=$(mktemp "$data_dir/.tmp.XXXXXX")
    completed_count=0
    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        if [ "$status" != "Completed" ]
        then
            continue
        fi
        if [ -n "$filter_project" ] && [ "$project_id" != "$filter_project" ]
        then
            continue
        fi
        echo "$completed_date|$id|$project_id|$title|$priority|$status|$due_date|$category|$depends_on|$recurrence|$created_date|$completed_date" >> "$temp_file"
        completed_count=$((completed_count + 1))
    done < "$tasks_file"
    if [ -z "$filter_project" ]
    then
        echo "Completed Tasks Report | Date: $TODAY | Scope: All Projects | Tasks: $completed_count" > "$export_temp"
    else
        echo "Completed Tasks Report | Date: $TODAY | Project: $filter_project | Tasks: $completed_count" > "$export_temp"
    fi
    if [ -s "$temp_file" ]
    then
        sort "$temp_file" | while IFS='|' read -r sort_date id project_id title priority status due_date category depends_on recurrence created_date completed_date
        do
            echo "$id|$project_id|$title|$priority|$status|$due_date|$category|$depends_on|$recurrence|$created_date|$completed_date" >> "$export_temp"
        done
    fi
    mv "$export_temp" "$export_file"
    rm "$temp_file"
    echo ""
    echo "Exported $completed_count completed task(s) to $export_file."
    echo ""
}
#=====================================================================================================================================================================
# Display the last N entries of activity.log, or all entries for a given project or task ID
activity_history() 
{
    echo ""
    echo "========== ACTIVITY HISTORY =========="
    echo ""
    if [ ! -s "$activity_file" ]
    then
        echo "No activity recorded yet."
        echo ""
        return
    fi
    while true
    do
        echo "1. View last N entries"
        echo "2. View entries for a project or task ID"
        echo "0. Back to main menu"
        echo ""
        IFS= read -r -p "Enter your choice: " history_choice
        echo ""
        case "$history_choice" in
            1|2) break ;;
            0) return ;;
            *) echo "Invalid choice. Try again."
                echo "" ;;
        esac
    done
    case "$history_choice" in
        1)
            while true
            do
                IFS= read -r -p "Enter number of entries to show: " num_entries
                if [ -n "$num_entries" ] && echo "$num_entries" | grep '^[0-9][0-9]*$' > /dev/null && [ "$num_entries" -gt 0 ]
                then
                    break
                else
                    echo "Please enter a positive number. Try again."
                fi
            done
            echo ""
            tail -n "$num_entries" "$activity_file"
            ;;
        2)
            while true
            do
                IFS= read -r -p "Enter project or task ID (e.g. P001 or T014): " target_id
                if [ -n "$target_id" ] && echo "$target_id" | grep '^[PT][0-9][0-9][0-9]$' > /dev/null
                then
                    break
                else
                    echo "Invalid ID format. Try again."
                fi
            done
            echo ""
            if grep "$target_id" "$activity_file"
            then
                :
            else
                echo "No activity entries found for $target_id."
            fi
            ;;
    esac
    echo ""
}
#=====================================================================================================================================================================
check_notifications() {

# Get today's date
today=$(date +%F)

# Get the date after two days
two_days=$(date -d "+2 days" +%F)

# Read tasks from the tasks file
while IFS='|' read -r task_id project_id title priority status due_date category dependencies recurrence created completed
do

# Skip completed tasks
if [ "$status" = "Completed" ]; then
continue
fi

# Skip tasks without a due date
if [ -z "$due_date" ]; then
continue
fi

# Check if the task is overdue
if [[ "$due_date" < "$today" ]]; then

echo "$(date '+%F %T') | OVERDUE | Task $task_id: $title" >> "$notification_file"

# Check if the task is due within two days
elif [[ "$due_date" == "$today" || "$due_date" > "$today" ]] &&
[[ "$due_date" == "$two_days" || "$due_date" < "$two_days" ]]; then

echo "$(date '+%F %T') | DUE SOON | Task $task_id: $title" >> "$notification_file"

fi

done < "$tasks_file"

echo "Notifications checked successfully."

}
#=====================================================================================================================================================================
# Print command-line usage instructions
show_usage()
{
    echo "Usage: $0 [-h] [-f FILE] [-t YYYY-MM-DD] [-l] [-R] [-n]"
    echo "  -h        Show this help message and exit"
    echo "  -f FILE   Use FILE as the tasks file (default: ./data/tasks.txt)"
    echo "  -t DATE   Set reference date TODAY (YYYY-MM-DD)"
    echo "  -l        List tasks and exit"
    echo "  -R        Show project progress report and exit"
    echo "  -n        Run notification mode and exit"
}
#=====================================================================================================================================================================
# Parse CLI flags (-h, -f, -t, -l, -R, -n) with getopts
parse_args()
{
    run_list=0
    run_report=0
    run_notify=0
    while getopts ":hf:t:lRn" opt
    do
        case "$opt" in
            h)
                show_usage
                exit 0
                ;;
            f)
                if [ -z "$OPTARG" ]
                then
                    echo "Error: -f requires a file path." >&2
                    exit 2
                fi
                tasks_file="$OPTARG"
                ;;
            t)
                if ! echo "$OPTARG" | grep '^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$' > /dev/null ||
                   [ "$(date -d "$OPTARG" +%F 2>/dev/null)" != "$OPTARG" ]
                then
                    echo "Error: -t requires a valid date (YYYY-MM-DD)." >&2
                    exit 2
                fi
                TODAY="$OPTARG"
                ;;
            l)
                run_list=1
                ;;
            R)
                run_report=1
                ;;
            n)
                run_notify=1
                ;;
            \?)
                echo "Error: invalid option -$OPTARG" >&2
                show_usage >&2
                exit 1
                ;;
            :)
                echo "Error: option -$OPTARG requires an argument." >&2
                exit 1
                ;;
        esac
    done
    shift $((OPTIND - 1))
    if [ "$#" -gt 0 ]
    then
        echo "Error: unexpected argument: $1" >&2
        exit 2
    fi
    if [ "$run_list" -eq 1 ]
    then
        list_tasks
        exit 0
    fi
    if [ "$run_report" -eq 1 ]
    then
        project_progress_report
        exit 0
    fi
}
#=====================================================================================================================================================================
# Show an alert on startup for overdue tasks and non-completed tasks due within 2 days
startup_deadline_alert()
{
    if [ ! -s "$tasks_file" ]
    then
        return
    fi

    today_epoch=$(date -d "$TODAY" +%s)
    overdue_count=0
    soon_count=0

    while IFS='|' read -r id project_id title priority status due_date category depends_on recurrence created_date completed_date
    do
        if [ "$status" = "Completed" ]
        then
            continue
        fi

        due_epoch=$(date -d "$due_date" +%s)
        diff_days=$(( (due_epoch - today_epoch) / 86400 ))

        if [ "$diff_days" -lt 0 ]
        then
            overdue_count=$((overdue_count + 1))
        elif [ "$diff_days" -le 2 ]
        then
            soon_count=$((soon_count + 1))
        fi
    done < "$tasks_file"

    if [ "$overdue_count" -gt 0 ] || [ "$soon_count" -gt 0 ]
    then
        echo ""
        echo "========== DEADLINE ALERT ($TODAY) =========="
        echo "Overdue tasks: $overdue_count"
        echo "Due within 2 days (including today): $soon_count"
        echo "=============================================="
        echo ""
    fi
}
#=====================================================================================================================================================================
parse_args "$@"

if [ "$run_notify" -eq 1 ]
then
    check_notifications
    exit 0
fi
#=====================================================================================================================================================================
startup_deadline_alert
#=====================================================================================================================================================================
main_menu
