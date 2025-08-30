{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Serverless.Workflow.V1.Time where

import Data.Aeson.TH
import Data.Aeson (ToJSON, FromJSON)
import Data.Text (Text)
import GHC.Generics (Generic)

newtype Duration = Duration { unDuration :: Text }
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (ToJSON, FromJSON)

data Timeout = Timeout { after :: Duration }
  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Timeout)

data Schedule = Schedule
  { every :: Maybe Duration
  , cron  :: Maybe Text
  , after :: Maybe Duration
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Schedule)
