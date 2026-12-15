#!/bin/bash
main_menu() {
while true  #infinite loop
do
echo "================================"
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

case "$choice" in      #to check the value stored in choice that the user entered and run its task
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
0) echo "Goodbye!"; exit 0 ;;    #closes the programe successfully
*) echo "Invalid choice. Try again." ;;   #anything that didnt match the input that was enetered by the user
esac
done
}
