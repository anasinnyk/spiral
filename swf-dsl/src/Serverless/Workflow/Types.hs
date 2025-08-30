{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE StrictData #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Serverless.Workflow.Types
  ( Namespace(..)
  , Name(..)
  , SemVer(..)
  , Tags(..)
  , Metadata(..)
  ) where

import Data.Aeson (FromJSON, ToJSON, Value)
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)

newtype Namespace = Namespace { unNamespace :: Text }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (FromJSON, ToJSON)

newtype Name = Name { unName :: Text }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (FromJSON, ToJSON)

newtype SemVer = SemVer { unSemVer :: Text }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (FromJSON, ToJSON)

newtype Tags = Tags { unTags :: Map Text Value }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (FromJSON, ToJSON)

newtype Metadata = Metadata { unMetadata :: Map Text Value }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (FromJSON, ToJSON)
