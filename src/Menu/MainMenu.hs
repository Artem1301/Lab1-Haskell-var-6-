module Menu.MainMenu where

import Database.PostgreSQL.Simple (Connection)

import System.Exit (exitSuccess)
import Utils.Prompt
import Utils.MenuDisplay
import Menu.StudentMenu
import Menu.TeacherMenu
import Menu.ManagementMenu

mainMenu :: Connection -> IO ()
mainMenu conn = do
    showMenu "UNIVERSITY SYSTEM MENU"
        [ " [1] Student Menu"
        , " [2] Teacher Menu"
        , " [3] Management Menu"
        , " [0] Exit"
        ]
    choice <- prompt "Choose: "
    putStrLn ""
    
    case choice of
        "1" -> studentMenu conn >> mainMenu conn
        "2" -> teacherMenu conn >> mainMenu conn
        "3" -> managementMenu conn >> mainMenu conn
        "0" -> exitSuccess
        _   -> putStrLn "Invalid choice!" >> mainMenu conn
