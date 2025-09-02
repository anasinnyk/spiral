{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE StrictData #-}
{-# LANGUAGE TemplateHaskell #-}

module Serverless.Workflow.V1.Time where

import Data.Aeson (FromJSON, ToJSON)
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)

newtype Duration = Duration {unDuration :: Text}
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (ToJSON, FromJSON)

newtype Timeout = Timeout {after :: Duration}
  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields = True} ''Timeout)

data Schedule = Schedule
  { every :: Maybe Duration
  , cron :: Maybe Text
  , after :: Maybe Duration
  }
  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields = True} ''Schedule)
