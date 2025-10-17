{-# LANGUAGE OverloadedStrings #-}

module Menu.StudentMenu where

import Database.PostgreSQL.Simple (Connection)
import Database.Entity (Student(..), Question(..), Answer(..))
import qualified Data.Text as T
import Utils.Prompt
import Utils.MenuDisplay
import Database.DAO.StudentDao
import Database.DAO.TopicDao
import Database.DAO.QuestionDao
import Database.DAO.AnswerDao
import Database.AssignmentLogic
import Database.Printable

studentMenu :: Connection -> IO ()
studentMenu conn = do
    showMenu "STUDENT MENU"
        [ " [1] View my assigned topics"
        , " [2] Choose a new topic"
        , " [3] View questions & answers by topic"
        , " [4] Ask a question"
        , " [0] Back to Main Menu"
        ]
    
    choice <- prompt "Choose: "
    putStrLn ""
    
    case choice of
        "1" -> viewMyTopics conn >> studentMenu conn
        "2" -> chooseTopicStudent conn >> studentMenu conn
        "3" -> viewQuestionsAndAnswers conn >> studentMenu conn
        "4" -> askNewQuestion conn >> studentMenu conn
        "0" -> return ()
        _   -> putStrLn "Invalid choice!" >> studentMenu conn

viewMyTopics :: Connection -> IO ()
viewMyTopics conn = do
    mStudentId <- promptInt "Enter your Student ID: "
    case mStudentId of
        Nothing -> putStrLn "Invalid ID!"
        Just studentId -> do
            maybeStudent <- getStudentById conn studentId
    case maybeStudent of
        Nothing -> return ()
        Just student -> do
            topics <- getStudentTopics conn studentId
            if null topics
                then putStrLn "You are not assigned to any topics."
            else do
                putStrLn $ "\n---- TOPICS FOR " ++ T.unpack (studentName student) ++ " ----"
                printMany topics

chooseTopicStudent :: Connection -> IO ()
chooseTopicStudent conn = do
    mStudentId <- promptInt "Enter your Student ID: "
    case mStudentId of
        Nothing -> putStrLn "Invalid Student ID!"
        Just studentId -> do
            maybeStudent <- getStudentById conn studentId
    case maybeStudent of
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
            result <- assignStudentToTopic conn topicId studentId

    case result of
        Right _ -> putStrLn "Successfully assigned!"
        Left err -> putStrLn $ "Error: " ++ err

viewQuestionsAndAnswers :: Connection -> IO ()
viewQuestionsAndAnswers conn = do
    mStudentId <- promptInt "Enter your Student ID: "
    case mStudentId of
        Nothing -> putStrLn "Invalid Student ID!"
        Just studentId -> do
            maybeStudent <- getStudentById conn studentId
    case maybeStudent of
        Nothing -> return ()
        Just _ -> do
            topics <- getStudentTopics conn studentId
            if null topics
                then putStrLn "You are not assigned to any topics."
            else do
                putStrLn "\n---- YOUR TOPICS ----"
                printMany topics
                            
    mTopicId <- promptInt "\nEnter Topic ID to view questions: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
            isAssigned <- checkStudentTopicAccess conn studentId topicId
            if not isAssigned
                then putStrLn $ "Error: You are not assigned to topic #" ++ show topicId
            else do
                questions <- getQuestionsByTopicId conn topicId
            if null questions
                then putStrLn "No questions in this topic yet."
            else do
                putStrLn "\n---- QUESTIONS AND ANSWERS ----"
                mapM_ (printQuestionWithAnswers conn) questions

printQuestionWithAnswers :: Connection -> Question -> IO ()
printQuestionWithAnswers conn question = do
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

printAnswerIndented :: Answer -> IO ()
printAnswerIndented answer = do
    let aid = maybe "?" show (answerId answer)
    putStrLn $ "    [Answer #" ++ aid ++ " by Teacher #" ++ show (answerTeacherId answer) ++ "]"
    putStrLn $ "    " ++ T.unpack (answerText answer)

askNewQuestion :: Connection -> IO ()
askNewQuestion conn = do
    mStudentId <- promptInt "Enter your Student ID: "
    case mStudentId of
        Nothing -> putStrLn "Invalid Student ID!"
        Just studentId -> do
            maybeStudent <- getStudentById conn studentId
    case maybeStudent of
        Nothing -> return ()
        Just _ -> do
            topics <- getStudentTopics conn studentId
            if null topics
                then putStrLn "You are not assigned to any topics."
            else do
                putStrLn "\n---- YOUR TOPICS ----"
                printMany topics
                            
    mTopicId <- promptInt "\nEnter Topic ID for your question: "
    case mTopicId of
        Nothing -> putStrLn "Invalid Topic ID!"
        Just topicId -> do
            isAssigned <- checkStudentTopicAccess conn studentId topicId
            if not isAssigned
                then putStrLn $ "Error: You are not assigned to topic #" ++ show topicId
            else do
                questionText <- promptText "Enter your question: "
            if T.null questionText
                then putStrLn "Question cannot be empty!"
            else do
                result <- createQuestion conn topicId studentId questionText
    case result of
        Right qid -> putStrLn $ "Question created with ID: " ++ show qid
        Left err -> putStrLn $ "Error: " ++ err