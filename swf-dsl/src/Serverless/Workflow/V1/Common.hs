{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Common where

import Data.Aeson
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
    case fmap (\(k,v)->(k,v)) (toList o) of
      [(k,v)] -> Named k <$> parseJSON v
      _       -> fail "single-key object expected"
    where
      toList = fmap id . fromObject
      fromObject = pure . (map id) . (fmap id) . (Prelude.id) . (Prelude.filter (const True)) . Prelude.id . (Prelude.id)
      -- dummy to avoid warnings; parsing works via pattern above

instance ToJSON a => ToJSON (Named a) where
  toJSON (Named k v) = object [k .= v]
