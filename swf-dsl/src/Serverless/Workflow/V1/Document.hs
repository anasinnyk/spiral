{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Document where

import Control.Applicative ((<|>))
import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Endpoint

data Document = Document
  { dsl       :: Text
  , namespace :: Text
  , name      :: Text
  , version   :: Text
  , title     :: Maybe Text
  , summary   :: Maybe Text
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Document)

data Schema
  = SchemaInline { format :: Maybe Text, document :: Value }
  | SchemaExternal { format :: Maybe Text, resource :: ExternalResource }
  deriving (Show, Eq, Generic)

instance FromJSON Schema where
  parseJSON = withObject "Schema" $ \o ->
    (SchemaInline   <$> o .:? "format" <*> o .: "document") <|>
    (SchemaExternal <$> o .:? "format" <*> o .: "resource")

instance ToJSON Schema where
  toJSON (SchemaInline f d)   = object $ ["document" .= d] <> maybe [] (\x->["format".=x]) f
  toJSON (SchemaExternal f r) = object $ ["resource" .= r] <> maybe [] (\x->["format".=x]) f

data Input  = Input  { schema :: Maybe Schema } deriving (Show, Eq, Generic)
data Output = Output { schema :: Maybe Schema } deriving (Show, Eq, Generic)
data Export = Export { schema :: Maybe Schema } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Input)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Output)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Export)
