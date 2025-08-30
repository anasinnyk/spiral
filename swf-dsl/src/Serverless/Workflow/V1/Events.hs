{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Events where

import Control.Applicative ((<|>))
import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Expr

data EventProperties = EventProperties
  { type_   :: Text
  , source  :: Text
  , data_   :: Maybe Value
  } deriving (Show, Eq, Generic)

$(deriveJSON defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "type_" -> "type"
      "data_" -> "data"
      x       -> x
  } ''EventProperties)

data EventConsumptionStrategy
  = ConsumeAll  { all  :: [EventProperties] }
  | ConsumeOne  { one  :: EventProperties }
  deriving (Show, Eq, Generic)

instance ToJSON EventConsumptionStrategy where
  toJSON (ConsumeAll xs) = object ["all" .= xs]
  toJSON (ConsumeOne x)  = object ["one" .= x]

instance FromJSON EventConsumptionStrategy where
  parseJSON = withObject "EventConsumptionStrategy" $ \o ->
    (ConsumeAll <$> o .: "all") <|> (ConsumeOne <$> o .: "one")
