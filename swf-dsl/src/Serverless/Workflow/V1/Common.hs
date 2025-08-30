{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Common where

import Data.Aeson
import Data.Aeson.Key (fromText, toText)
import qualified Data.Aeson.KeyMap as KM
import Data.Aeson.TH
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)

data FlowDirective = Continue | End | Next Text
  deriving (Show, Eq, Generic)

instance ToJSON FlowDirective where
  toJSON Continue = String "continue"
  toJSON End      = String "end"
  toJSON (Next n) = String n

instance FromJSON FlowDirective where
  parseJSON = withText "FlowDirective" $ \t ->
    pure $ case t of
      "continue" -> Continue
      "end"      -> End
      _          -> Next t

data Named a = Named { name :: Text, value :: a }
  deriving (Show, Eq, Generic)

instance FromJSON a => FromJSON (Named a) where
  parseJSON = withObject "Named" $ \o ->
    case KM.toList o of
      [(k,v)] -> Named (toText k) <$> parseJSON v
      _       -> fail "single-key object expected"

instance ToJSON a => ToJSON (Named a) where
  toJSON (Named k v) = object [fromText k .= v]
