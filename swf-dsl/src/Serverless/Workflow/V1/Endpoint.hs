{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Endpoint where

import Control.Applicative ((<|>))
import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Expr

data Endpoint
  = EndpointUri Text
  | EndpointExpr RuntimeExpression
  deriving (Show, Eq, Generic)

instance ToJSON Endpoint where
  toJSON (EndpointUri u)  = String u
  toJSON (EndpointExpr e) = toJSON e

instance FromJSON Endpoint where
  parseJSON v =
    (EndpointExpr <$> parseJSON v) <|>
    (EndpointUri  <$> parseJSON v)

data ExternalResource = ExternalResource
  { name     :: Maybe Text
  , endpoint :: Endpoint
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''ExternalResource)
