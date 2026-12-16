
#!/bin/bash

data_dir="./data"  # will create a variable called data_dir and store in it the folder data
projects_file="$data_dir/projects.txt"  # will create a variable called projects_file and store inside it the file projects.txt so it makes it shorter and easier when writing the code
tasks_file="$data_dir/tasks.txt"
counters_file="$data_dir/counters.txt"
activity_file="$data_dir/activity.log"
notification_file="$data_dir/notifications.log"

mkdir -p "$data_dir"
touch "$projects_file" "$tasks_file" "$activity_file" "$notification_file"

if [ ! -f "$counters_file" ]
then
    echo "last_project=0" > "$counters_file"
    echo "last_task=0" >> "$counters_file"
fi

TODAY="${TODAY:-$(date +%F)}"  #if Today already has a value it will use that value if it's empty it will use the date from date +%F
#$F gives the date format like this=year-month-day

main_menu() {
while true  #infinite loop
do
echo "================================"   #will print these options for the user to choose from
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

case "$choice" in      #to check the value stored in choice that the user has entered and run its task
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
0) echo "Goodbye!"; exit 0 ;;    #closes the program successfully
*) echo "Invalid choice. Try again." ;;   #* means anything that didn't match the input that was entered by the user
esac
done
}

manage_projects(){  #created a function called manage_projects

echo "==== MANAGE PROJECTS ===="  #will display these options on the screen
echo "1.Add project"
echo "2.List projects"
echo "3.Archive project"
echo "0.To go back to the main menu"

read -r -p "enter your choice: " choice

case "$choice" in 
1) add_projects ;;    #;; marks the end of each case
2) list_projects ;;
3) archive_projects ;;
0) return ;;   # will exit this function and go back to the main menu
*) echo "invalid choice" ;;
esac
}

add_projects(){

read -r -p "enter project name: " proname
read -r -p "enter owner's name: " owner

project_number=$(grep "^last_project=" "$counters_file" | cut -d'=' -f2) #will grep the beginning of the line that starts with last_project in the counters_file
#then it will move to the next command that will separate it in half and take the second part which is the number of the project

project_number=${project_number:-0}
project_number=$((project_number + 1)) # will add one to the number of projects because we are adding another one

project_id="$project_number" #project's ID is the same as the project's number

created_date="$TODAY"
status="Active"

echo "$project_id|$proname|$owner|$created_date|$status" >> "$projects_file" #will print this at the end of projects_file because >> is used to add new text at the end of the file without deleting the old content

last_task=$(grep "^last_task=" "$counters_file" | cut -d'=' -f2) # Save the old task number before replacing the counters file
last_task=${last_task:-0}

echo "last_project=$project_number" > "$counters_file"    #to replace the old content in the file we use >
echo "last_task=$last_task" >> "$counters_file"    #add another line and not replace

echo "Project added successfully!"
echo "Project ID: $project_id"
}

list_projects(){
echo "========== PROJECT LIST =========="

if [ ! -s "$projects_file" ]  #if projects_file is empty it will tell the user that there's no projects found
then
echo "No projects found"
return  #will stop the current function and go back to the previous menu which is manage_projects
fi

while IFS= read -r line || [ -n "$line" ] #will keep being in the loop until it reads all the lines
do
project_id=$(echo "$line" | cut -d'|' -f1)  #first it will print the entire line then it will separate the informations and take the first field
project_name=$(echo "$line" | cut -d'|' -f2) #we use $(...) to save the results in projects_name
project_owner=$(echo "$line" | cut -d'|' -f3)
created_date=$(echo "$line" | cut -d'|' -f4)
status=$(echo "$line" | cut -d'|' -f5)

echo "project id = $project_id" 
echo "project name = $project_name" 
echo "project owner = $project_owner" 
echo "created date= $created_date" 
echo "status= $status" 
echo "=================================" #tp separate between projects
done < "$projects_file"  #very very important (means it will read the input from file named projects_file)
}

archive_projects(){
echo "===== ARCHIVE PROJECT ====="

read -r -p "Enter project ID: " archive_id

if [ -z "$archive_id" ]
then
echo "Project ID cannot be empty."
return
fi

temp_file="$projects_file.tmp" #creates a variable that stores the path of a temporary file
> "$temp_file"  #we use a temp _file to update the project information without directly editing the original file

found=0  #means we haven't found the project yet

while IFS= read -r line || [ -n "$line" ]   #it will start to read lines from projects_file
do
project_id=$(echo "$line" | cut -d'|' -f1) #will store the ID for the projects saved in projects_file

if [ "$project_id" = "$archive_id" ]   #it will chech whether the ID of the project matches the ID of the project the user wants to archive
then
proname=$(echo "$line" | cut -d'|' -f2) #then we will get the project name from field 2
owner=$(echo "$line" | cut -d'|' -f3) # and owner's name from field 3
created_date=$(echo "$line" | cut -d'|' -f4)   #and the creation date from field 4

echo "$project_id|$proname|$owner|$created_date|Archived" >> "$temp_file"   #it writes the project's information into the temporary file, but changes its status to Archived

found=1   #means we found the project
else   #if project IDs didn't match we enter here
echo "$line" >> "$temp_file"   # writes the original project information without changing anything and it adds that line to the temporary file
fi
done < "$projects_file"

mv "$temp_file" "$projects_file"   #mv means move (it will replace the original projects file with the temporary file)

if [ "$found" -eq 1 ]  # check whether the project is found
then
echo "Project archived successfully!"
else
echo "Project not found."
fi
}

change_task_status(){}

main_menu





