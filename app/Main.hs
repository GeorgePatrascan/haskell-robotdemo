module Main (main) where

import Robot
import Control.Monad.State (execState)
import Control.Monad.Reader (runReader)

main :: IO ()
main = do
  let start = Robot (Position 0 0) North
  putStrLn $ "Starting robot: " ++ show start

  let moved = move start
  putStrLn $ "Moved forward: " ++ show moved

  -- let turnedLeft = execState (execute TurnLeft) start
  let turnedWestward = execState (execute TurnLeft) moved

  putStrLn $ "Turned left: " ++ show turnedWestward

  -- let turnedRight = execState (execute TurnRight) start
  let turnedEastward = execState (execute TurnRight) $ execState (execute TurnRight) turnedWestward

  putStrLn $ "Turned right: " ++ show turnedEastward

  -- Demonstrate safeMove with a test grid
  putStrLn $ "Demonstrating safe moving on the grid"
  let grid = testGrid
      safeResult = runReader (safeMove (Robot (Position 0 1) North)) grid
  putStrLn $ "Safe move from (0,1) North: " ++ show safeResult
