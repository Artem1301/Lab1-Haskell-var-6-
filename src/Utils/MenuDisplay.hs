module Utils.MenuDisplay where

showMenu :: String -> [String] -> IO ()
showMenu title items = do
    putStrLn "\n======================================"
    putStrLn $ "          " ++ title
    putStrLn "======================================"
    mapM_ putStrLn items
    putStrLn "--------------------------------------"
