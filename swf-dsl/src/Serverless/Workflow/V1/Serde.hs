{-# LANGUAGE TemplateHaskell #-}
module Serverless.Workflow.V1.Serde where

import Data.Aeson.TH

fieldMod :: String -> String
fieldMod = \case
  "do_"   -> "do"
  "if_"   -> "if"
  "then_" -> "then"
  "else_" -> "else"
  "type_" -> "type"
  "instance_" -> "instance"
  other   -> reverse . dropWhile (== '_') . reverse $ other

swOptions :: Options
swOptions = defaultOptions
  { fieldLabelModifier = fieldMod
  , omitNothingFields  = True
  }
