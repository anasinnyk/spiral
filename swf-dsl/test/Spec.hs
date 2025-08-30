{-# LANGUAGE OverloadedStrings #-}
module Main where

import qualified Golden
import Test.Tasty

main :: IO ()
main = do
  -- Uncomment the line below to regenerate golden files when needed
  -- Golden.createGoldenFiles
  
  defaultMain tests

tests :: TestTree
tests = testGroup "Serverless Workflow DSL Tests"
  [ Golden.goldenTests
  ]