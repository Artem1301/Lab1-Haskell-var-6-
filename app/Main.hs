{-# LANGUAGE OverloadedStrings #-}

module Main where

import Database.Connection
import Menu.MainMenu

main :: IO ()
main = do
    putStrLn "\n"
    putStrLn "   University Service Management System"
    putStrLn "\n"
    
    conn <- getConnection
    putStrLn "Connected to database.\n"
    
    mainMenu conn
    
    closeConnection conn
