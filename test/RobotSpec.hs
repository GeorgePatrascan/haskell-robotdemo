module RobotSpec (spec) where

import Test.Hspec
import Robot
import Control.Monad.State
import Control.Monad.Reader
import Control.Monad.Writer (runWriter)

spec :: Spec
spec = do
  describe "Robot movement" $ do
    let start = Robot (Position 0 0) North

    it "moves forward when facing North" $ do
      move start `shouldBe` Robot (Position 0 1) North

    it "moves forward when facing East" $ do
      move (Robot (Position 0 0) East) `shouldBe` Robot (Position 1 0) East

    it "moves forward when facing South" $ do
      move (Robot (Position 0 0) South) `shouldBe` Robot (Position 0 (-1)) South

    it "moves forward when facing West" $ do
      move (Robot (Position 0 0) West) `shouldBe` Robot (Position (-1) 0) West

    it "turns left from North to West" $ do
      let r = execState (execute TurnLeft) start
      r `shouldBe` Robot (Position 0 0) West

    it "turns right from North to East" $ do
      let r = execState (execute TurnRight) start
      r `shouldBe` Robot (Position 0 0) East

    it "turns left from East to North" $ do
      let r = execState (execute TurnLeft) (Robot (Position 0 0) East)
      r `shouldBe` Robot (Position 0 0) North

    it "turns right from West to North" $ do
      let r = execState (execute TurnRight) (Robot (Position 0 0) West)
      r `shouldBe` Robot (Position 0 0) North

  describe "Robot edge cases and grid safety" $ do
    let grid = testGrid
    let safe robot = runReader (safeMove robot) grid

    it "moves to a safe position" $ do
      let robot = Robot (Position 0 0) North
      safe robot `shouldBe` Just (Robot (Position 0 1) North)

    it "does not move to an unsafe position" $ do
      let robot = Robot (Position 0 1) North -- next is (0,2) which is False
      safe robot `shouldBe` Nothing

    it "does not move outside the grid (position not found)" $ do
      let robot = Robot (Position 10 10) North
      safe robot `shouldBe` Nothing

    it "can move to a safe position at the edge of the grid" $ do
      let robot = Robot (Position 4 1) North -- next is (4,2) which is True
      safe robot `shouldBe` Just (Robot (Position 4 2) North)
    
    it "does not move outside the grid boundaries" $ do
      let robot = Robot (Position 0 2) North -- next is (0,3) which is False
      safe robot `shouldBe` Nothing 

  describe "Move logging" $ do
    let start = Robot (Position 0 0) North

    it "returns the new robot and logs the move" $ do
        let (newRobot, logMsg) = runWriter (moveAndRecord start)
        newRobot `shouldBe` Robot (Position 0 1) North
        logMsg `shouldBe` ["Moved to Position 0 1"]

    it "logs each move correctly in sequence" $ do
        let (first, _) = runWriter (moveAndRecord start)
        let (second, log2) = runWriter (moveAndRecord first)
        second `shouldBe` Robot (Position 0 2) North
        log2 `shouldBe` ["Moved to Position 0 2"]