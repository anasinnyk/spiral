{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Task.Base where

import Data.Aeson
import Data.Aeson.TH
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Common
import Serverless.Workflow.V1.Document
import Serverless.Workflow.V1.Expr
import Serverless.Workflow.V1.Time

opts :: Options
opts = defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "if_"   -> "if"
      "then_" -> "then"
      x       -> x
  }

data TaskBase = TaskBase
  { if_      :: Maybe RuntimeExpression
  , input    :: Maybe Input
  , output   :: Maybe Output
  , export   :: Maybe Export
  , timeout  :: Maybe Timeout
  , then_    :: Maybe FlowDirective
  , metadata :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)

$(deriveJSON opts ''TaskBase)
