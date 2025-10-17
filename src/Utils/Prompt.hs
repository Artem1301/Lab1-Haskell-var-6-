module Utils.Prompt where

import qualified Data.Text as T
import System.IO (hFlush, stdout)
import Text.Read (readMaybe)

prompt :: String -> IO String
prompt msg = do
    putStr msg
    hFlush stdout
    getLine

promptInt :: String -> IO (Maybe Int)
promptInt msg = readMaybe <$> prompt msg

promptText :: String -> IO T.Text
promptText msg = T.pack <$> prompt msg
