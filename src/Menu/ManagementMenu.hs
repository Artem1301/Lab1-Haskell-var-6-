{-# LANGUAGE OverloadedStrings #-}

module Menu.ManagementMenu where

import Database.PostgreSQL.Simple (Connection)
import Database.Entity (Student(..), Teacher(..))
import qualified Data.Text as T
import Utils.Prompt
import Utils.MenuDisplay
import Database.DAO.StudentDao
import Database.DAO.TeacherDao
import Database.DAO.TopicDao
import Database.DAO.TaskDao
import Database.Printable

managementMenu :: Connection -> IO ()
managementMenu conn = do
    showMenu "MANAGEMENT MENU"
        [ " [1] Add new student"
        , " [2] Add new teacher"
        , " [3] Update student info"
        , " [4] Update teacher info"
        , " [5] Add new topic"
        , " [6] Add new task"
        , " [7] Delete student"
        , " [8] Delete teacher"
        , " [9] Delete topic"
        , " [10] Delete task"
        , " [11] View all students"
        , " [12] View all teachers"
        , " [0] Back to Main Menu"
        ]
    
    choice <- prompt "Choose: "
    putStrLn ""
    
    case choice of
        "1"  -> addNewStudent conn >> managementMenu conn
        "2"  -> addNewTeacher conn >> managementMenu conn
        "3"  -> updateStudentInfo conn >> managementMenu conn
        "4"  -> updateTeacherInfo conn >> managementMenu conn
        "5"  -> addNewTopic conn >> managementMenu conn
        "6"  -> addNewTask conn >> managementMenu conn
        "7"  -> deleteStudentById conn >> managementMenu conn
        "8"  -> deleteTeacherById conn >> managementMenu conn
        "9"  -> deleteTopicById conn >> managementMenu conn
        "10" -> deleteTaskById conn >> managementMenu conn
        "11" -> viewAllStudents conn >> managementMenu conn
        "12" -> viewAllTeachers conn >> managementMenu conn
        "0"  -> return ()
        _    -> putStrLn "Invalid choice!" >> managementMenu conn

viewAllStudents :: Connection -> IO ()
viewAllStudents conn = do
    students <- getAllStudents conn
    if null students
        then putStrLn "No students in database."
    else do
        putStrLn "\n---- ALL STUDENTS ----"
        printMany students

viewAllTeachers :: Connection -> IO ()
viewAllTeachers conn = do
    teachers <- getAllTeachers conn
    if null teachers
        then putStrLn "No teachers in database."
    else do
        putStrLn "\n---- ALL TEACHERS ----"
        printMany teachers            

addNewStudent :: Connection -> IO ()
addNewStudent conn = do
    name <- promptText "Enter student name: "
    if T.null name
        then putStrLn "Name cannot be empty!"
    else do
        group <- promptText "Enter student group: "
    if T.null group
        then putStrLn "Group cannot be empty!"
    else do
        email <- promptText "Enter student email: "
    if T.null email
        then putStrLn "Email cannot be empty!"
    else do
        _ <- createStudent conn name group email
        putStrLn "Student created."

addNewTeacher :: Connection -> IO ()
addNewTeacher conn = do
    name <- promptText "Enter teacher name: "
    if T.null name
        then putStrLn "Name cannot be empty!"
    else do
        positionInput <- prompt "Enter teacher position (or press Enter to skip): "
        let position = if null positionInput then Nothing else Just (T.pack positionInput)
            
    email <- promptText "Enter teacher email: "
    if T.null email
        then putStrLn "Email cannot be empty!"
    else do
        _ <- createTeacher conn name position email
        putStrLn "Teacher created."

updateStudentInfo :: Connection -> IO ()
updateStudentInfo conn = do
    students <- getAllStudents conn
    if null students
        then putStrLn "No students in database."
    else do
        putStrLn "\n---- ALL STUDENTS ----"
        printMany students
            
    mStudentId <- promptInt "\nEnter Student ID to update: "
    case mStudentId of
        Nothing -> putStrLn "Invalid Student ID!"
        Just studentId -> do
        maybeStudent <- getStudentById conn studentId
    case maybeStudent of
        Nothing -> return ()
        Just student -> do
        putStrLn $ "\nCurrent info: " ++ T.unpack (studentName student) 
                ++ " | " ++ T.unpack (studentGroup student) 
                ++ " | " ++ T.unpack (studentEmail student)

        nameInput <- prompt "Enter new name: "
        let name = if null nameInput then studentName student else T.pack nameInput

        groupInput <- prompt "Enter new group: "
        let group = if null groupInput then studentGroup student else T.pack groupInput

        emailInput <- prompt "Enter new email: "
        let email = if null emailInput then studentEmail student else T.pack emailInput
                            
        result <- updateStudent conn studentId name group email
        case result of
        Just _ -> putStrLn "Student updated successfully!"
        Nothing -> putStrLn "Failed to update student."

updateTeacherInfo :: Connection -> IO ()
updateTeacherInfo conn = do
    teachers <- getAllTeachers conn
    if null teachers
        then putStrLn "No teachers in database."
    else do
        putStrLn "\n---- ALL TEACHERS ----"
        printMany teachers
            
    mTeacherId <- promptInt "\nEnter Teacher ID to update: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid Teacher ID!"
        Just teacherId -> do
        maybeTeacher <- getTeacherById conn teacherId
    case maybeTeacher of
        Nothing -> return ()
        Just teacher -> do
        putStrLn $ "\nCurrent info: " ++ T.unpack (teacherName teacher) 
                ++ " | " ++ maybe "-" T.unpack (teacherPosition teacher)
                ++ " | " ++ T.unpack (teacherEmail teacher)
                            
        nameInput <- prompt "Enter new name: "
            let name = if null nameInput then teacherName teacher else T.pack nameInput

        positionInput <- prompt "Enter new position: "
            let position = if null positionInput
                then teacherPosition teacher
                else Just (T.pack positionInput)

        emailInput <- prompt "Enter new email: "
            let email = if null emailInput then teacherEmail teacher else T.pack emailInput
                            
            result <- updateTeacher conn teacherId name position email
    case result of
        Just _ -> putStrLn "Teacher updated successfully!"
        Nothing -> putStrLn "Failed to update teacher."

addNewTopic :: Connection -> IO ()
addNewTopic conn = do
    title <- promptText "Enter topic title: "
    if T.null title
        then putStrLn "Title cannot be empty!"
    else do
        descriptionInput <- prompt "Enter topic description (or press Enter to skip): "
    let description = if null descriptionInput then "" else T.pack descriptionInput
            
    newId <- createTopic conn title description
    putStrLn $ "Topic created with ID: " ++ show newId

addNewTask :: Connection -> IO ()
addNewTask conn = do
    topics <- getAllTopics conn
    if null topics
        then putStrLn "No topics available. Create a topic first."
    else do
        putStrLn "\n---- ALL TOPICS ----"
        printMany topics
            
        mTopicId <- promptInt "\nEnter Topic ID for the task: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
        description <- promptText "Enter task description: "
        if T.null description
            then putStrLn "Description cannot be empty!"
        else do
            deadline <- promptText "Enter deadline (YYYY-MM-DD): "
            result <- createTask conn topicId description deadline
    case result of
        Just newId -> putStrLn $ "Task created with ID: " ++ show newId
        Nothing -> putStrLn "Failed to create task. Check if topic exists."

deleteStudentById :: Connection -> IO ()
deleteStudentById conn = do
    students <- getAllStudents conn
    if null students
        then putStrLn "No students in database."
    else do
        putStrLn "\n---- ALL STUDENTS ----"
        printMany students
            
    mStudentId <- promptInt "\nEnter Student ID to delete: "
    case mStudentId of
        Nothing -> putStrLn "Invalid Student ID!"
        Just studentId -> do
        result <- deleteStudent conn studentId
    case result of
        Just _ -> putStrLn "Student deleted successfully!"
        Nothing -> putStrLn "Student not found."

deleteTeacherById :: Connection -> IO ()
deleteTeacherById conn = do
    teachers <- getAllTeachers conn
    if null teachers
        then putStrLn "No teachers in database."
    else do
        putStrLn "\n---- ALL TEACHERS ----"
        printMany teachers
            
        mTeacherId <- promptInt "\nEnter Teacher ID to delete: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid Teacher ID!"
        Just teacherId -> do
        result <- deleteTeacher conn teacherId
    case result of
        Just _ -> putStrLn "Teacher deleted successfully!"
        Nothing -> putStrLn "Teacher not found."

deleteTopicById :: Connection -> IO ()
deleteTopicById conn = do
    topics <- getAllTopics conn
    if null topics
        then putStrLn "No topics in database."
    else do
        putStrLn "\n---- ALL TOPICS ----"
        printMany topics
            
    mTopicId <- promptInt "\nEnter Topic ID to delete: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
        result <- deleteTopic conn topicId
    case result of
        Just _ -> putStrLn "Topic deleted successfully!"
        Nothing -> putStrLn "Topic not found."

deleteTaskById :: Connection -> IO ()
deleteTaskById conn = do
    tasks <- getAllTasks conn
    if null tasks
        then putStrLn "No tasks in database."
    else do
        putStrLn "\n---- ALL TASKS ----"
        printMany tasks
            
    mTaskId <- promptInt "\nEnter Task ID to delete: "
    case mTaskId of
        Nothing -> putStrLn "Invalid Task ID!"
        Just taskId -> do
        result <- deleteTask conn taskId
    case result of
        Just _ -> putStrLn "Task deleted successfully!"
        Nothing -> putStrLn "Task not found."