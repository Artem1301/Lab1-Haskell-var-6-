{-# LANGUAGE OverloadedStrings #-}

module Menu.TeacherMenu where

import Database.PostgreSQL.Simple (Connection)
import Database.Entity (Teacher(..), Question(..), Answer(..))
import qualified Data.Text as T
import Menu.StudentMenu (printAnswerIndented)
import Utils.Prompt
import Utils.MenuDisplay
import Database.DAO.TeacherDao
import Database.DAO.TopicDao
import Database.DAO.QuestionDao
import Database.DAO.AnswerDao
import Database.AssignmentLogic
import Database.Printable

teacherMenu :: Connection -> IO ()
teacherMenu conn = do
    showMenu "TEACHER MENU"
        [ " [1] View my assigned topics"
        , " [2] Choose a new topic"
        , " [3] View questions by topic"
        , " [4] Answer a question"
        , " [0] Back to Main Menu"
        ]
    
    choice <- prompt "Choose: "
    putStrLn ""
    
    case choice of
        "1" -> viewMyTeacherTopics conn >> teacherMenu conn
        "2" -> chooseTopicTeacher conn >> teacherMenu conn
        "3" -> viewQuestionsForTeacher conn >> teacherMenu conn
        "4" -> answerQuestion conn >> teacherMenu conn
        "0" -> return ()
        _   -> putStrLn "Invalid choice!" >> teacherMenu conn

viewMyTeacherTopics :: Connection -> IO ()
viewMyTeacherTopics conn = do
    mTeacherId <- promptInt "Enter your Teacher ID: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid ID!"
        Just teacherId -> do
            maybeTeacher <- getTeacherById conn teacherId
    case maybeTeacher of
        Nothing -> return ()
        Just teacher -> do
            topics <- getTeacherTopics conn teacherId
            if null topics
                then putStrLn "You are not assigned to any topics."
            else do
                putStrLn $ "\n---- TOPICS FOR " ++ T.unpack (teacherName teacher) ++ " ----"
                printMany topics

chooseTopicTeacher :: Connection -> IO ()
chooseTopicTeacher conn = do
    mTeacherId <- promptInt "Enter your Teacher ID: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid Teacher ID!"
        Just teacherId -> do
            maybeTeacher <- getTeacherById conn teacherId
    case maybeTeacher of
        Nothing -> return ()
        Just _ -> do
            allTopics <- getAllTopics conn
            if null allTopics
                then putStrLn "No topics available."
            else do
                putStrLn "\n---- ALL TOPICS ----"
                printMany allTopics
                            
    mTopicId <- promptInt "\nEnter Topic ID to assign: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
            result <- assignTeacherToTopic conn topicId teacherId
    case result of
         Right _ -> putStrLn "Successfully assigned!"
         Left err -> putStrLn $ "Error: " ++ err

viewQuestionsForTeacher :: Connection -> IO ()
viewQuestionsForTeacher conn = do
    mTeacherId <- promptInt "Enter your Teacher ID: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid Teacher ID!"
        Just teacherId -> do
            maybeTeacher <- getTeacherById conn teacherId
    case maybeTeacher of
        Nothing -> return ()
        Just _ -> do
            topics <- getTeacherTopics conn teacherId
            if null topics
                then putStrLn "You are not assigned to any topics."
            else do
                putStrLn "\n---- YOUR TOPICS ----"
                printMany topics
                            
    mTopicId <- promptInt "\nEnter Topic ID to view questions: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
            questions <- getQuestionsByTopicId conn topicId
            if null questions
                then putStrLn "No questions in this topic yet."
            else do
                putStrLn "\n---- QUESTIONS ----"
                mapM_ (printQuestionWithAnswersForTeacher conn) questions

printQuestionWithAnswersForTeacher :: Connection -> Question -> IO ()
printQuestionWithAnswersForTeacher conn question = do
    let qid = maybe "?" show (questionId question)
    putStrLn $ "\n[Question #" ++ qid ++ "]"
    putStrLn $ "Student ID: " ++ show (questionStudentId question)
    putStrLn $ "Text: " ++ T.unpack (questionText question)
    
    case questionId question of
        Nothing -> return ()
        Just qid' -> do
            answers <- getAnswersByQuestionId conn qid'
            if null answers
                then putStrLn "  No answers yet."
            else do
                putStrLn "  Answers:"
                mapM_ printAnswerIndented answers

answerQuestion :: Connection -> IO ()
answerQuestion conn = do
    mTeacherId <- promptInt "Enter your Teacher ID: "
    case mTeacherId of
        Nothing -> putStrLn "Invalid Teacher ID!"
        Just teacherId -> do
            maybeTeacher <- getTeacherById conn teacherId
    case maybeTeacher of
        Nothing -> return ()
        Just _ -> do
            topics <- getTeacherTopics conn teacherId
        if null topics
            then putStrLn "You are not assigned to any topics."
        else do
            putStrLn "\n---- YOUR TOPICS ----"
            printMany topics
                            
    mTopicId <- promptInt "\nEnter Topic ID: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
            questions <- getQuestionsByTopicId conn topicId
        if null questions
            then putStrLn "No questions in this topic."
        else do
            putStrLn "\n---- QUESTIONS ----"
            mapM_ printQuestionShort questions
                                            
    mQuestionId <- promptInt "\nEnter Question ID to answer: "
    case mQuestionId of
        Nothing -> putStrLn "Invalid Question ID!"
        Just questionId -> do
            answerText <- promptText "Enter your answer: "
        if T.null answerText
            then putStrLn "Answer cannot be empty!"
        else do
            result <- createAnswer conn questionId teacherId answerText
            
    case result of
        Right aid -> putStrLn $ "Answer created with ID: " ++ show aid
        Left err -> putStrLn $ "Error: " ++ err

printQuestionShort :: Question -> IO ()
printQuestionShort question = do
    let qid = maybe "?" show (questionId question)
    putStrLn $ "[#" ++ qid ++ "] " ++ T.unpack (questionText question)