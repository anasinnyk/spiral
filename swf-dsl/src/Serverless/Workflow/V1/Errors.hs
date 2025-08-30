{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Errors where

import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)

data ErrorDef = ErrorDef
  { type_     :: Maybe Text
  , status    :: Maybe Int
  , instance_ :: Maybe Text
  , title     :: Maybe Text
  , detail    :: Maybe Text
  } deriving (Show, Eq, Generic)

opts :: Options
opts = defaultOptions{omitNothingFields=True, fieldLabelModifier = \case
  "type_"     -> "type"
  "instance_" -> "instance"
  x           -> x }

$(deriveJSON opts ''ErrorDef)
