{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}
module Golden where

import Data.Aeson
import Data.Aeson.Encode.Pretty
import qualified Data.ByteString.Lazy as LBS
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Yaml as Yaml
import Serverless.Workflow.V1.Core
import System.FilePath
import Test.Tasty
import Test.Tasty.Golden

-- | Golden tests for the Serverless Workflow DSL
goldenTests :: TestTree
goldenTests = testGroup "Golden Tests"
  [ testGroup "YAML Round-trip Tests"
      [ goldenYamlRoundTrip "simple-workflow"
      , goldenYamlRoundTrip "comprehensive-workflow"
      ]
  , testGroup "JSON Serialization Tests"
      [ goldenJsonSerialization "simple-workflow"
      , goldenJsonSerialization "comprehensive-workflow"
      ]
  , testGroup "Pretty Print Tests"
      [ goldenPrettyPrint "simple-workflow"
      , goldenPrettyPrint "comprehensive-workflow"
      ]
  ]

-- | Test that parsing a YAML file and serializing it back produces the same result
goldenYamlRoundTrip :: String -> TestTree
goldenYamlRoundTrip name = goldenVsStringDiff testName diff goldenFile action
  where
    testName = name ++ "-yaml-roundtrip"
    goldenFile = "test/Golden/golden/" ++ name ++ "-roundtrip.yaml"
    inputFile = "test/Golden/data/" ++ name ++ ".yaml"
    
    diff ref new = ["diff", "--unified", ref, new]
    
    action = do
      yamlContent <- LBS.readFile inputFile
      case Yaml.decodeEither' (LBS.toStrict yamlContent) of
        Left err -> return $ L8.pack $ "Parse error: " ++ show err
        Right (workflow :: Workflow) -> 
          case Yaml.encode workflow of
            result -> return $ LBS.fromStrict result

-- | Test JSON serialization output
goldenJsonSerialization :: String -> TestTree
goldenJsonSerialization name = goldenVsStringDiff testName diff goldenFile action
  where
    testName = name ++ "-json-serialization"
    goldenFile = "test/Golden/golden/" ++ name ++ ".json"
    inputFile = "test/Golden/data/" ++ name ++ ".yaml"
    
    diff ref new = ["diff", "--unified", ref, new]
    
    action = do
      yamlContent <- LBS.readFile inputFile
      case Yaml.decodeEither' (LBS.toStrict yamlContent) of
        Left err -> return $ L8.pack $ "Parse error: " ++ show err
        Right (workflow :: Workflow) -> 
          return $ encode workflow

-- | Test pretty-printed JSON output
goldenPrettyPrint :: String -> TestTree
goldenPrettyPrint name = goldenVsStringDiff testName diff goldenFile action
  where
    testName = name ++ "-pretty-json"
    goldenFile = "test/Golden/golden/" ++ name ++ "-pretty.json"
    inputFile = "test/Golden/data/" ++ name ++ ".yaml"
    
    diff ref new = ["diff", "--unified", ref, new]
    
    config = defConfig { confIndent = Spaces 2, confCompare = compare }
    
    action = do
      yamlContent <- LBS.readFile inputFile
      case Yaml.decodeEither' (LBS.toStrict yamlContent) of
        Left err -> return $ L8.pack $ "Parse error: " ++ show err
        Right (workflow :: Workflow) -> 
          return $ encodePretty' config workflow

-- | Utility to create golden files when they don't exist
createGoldenFiles :: IO ()
createGoldenFiles = do
  let workflows = ["simple-workflow", "comprehensive-workflow"]
  mapM_ createGoldenFilesFor workflows

createGoldenFilesFor :: String -> IO ()
createGoldenFilesFor name = do
  let inputFile = "test/Golden/data/" ++ name ++ ".yaml"
  yamlContent <- LBS.readFile inputFile
  case Yaml.decodeEither' (LBS.toStrict yamlContent) of
    Left err -> putStrLn $ "Parse error for " ++ name ++ ": " ++ show err
    Right (workflow :: Workflow) -> do
      -- Create directories if they don't exist
      let goldenDir = "test/Golden/golden"
      
      -- Write JSON serialization
      LBS.writeFile (goldenDir </> name ++ ".json") (encode workflow)
      
      -- Write pretty JSON
      let config = defConfig { confIndent = Spaces 2, confCompare = compare }
      LBS.writeFile (goldenDir </> name ++ "-pretty.json") (encodePretty' config workflow)
      
      -- Write YAML round-trip
      LBS.writeFile (goldenDir </> name ++ "-roundtrip.yaml") (LBS.fromStrict $ Yaml.encode workflow)
      
      putStrLn $ "Created golden files for " ++ name
