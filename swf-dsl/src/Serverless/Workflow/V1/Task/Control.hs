{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Task.Control where

import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Common
import Serverless.Workflow.V1.Expr
import Serverless.Workflow.V1.Time

data SwitchCase = SwitchCase
  { when  :: RuntimeExpression
  , then_ :: FlowDirective
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "then_" -> "then"
      "data_" -> "data"
      x       -> x
  } ''SwitchCase)

data SwitchCfg = SwitchCfg
  { cases :: [SwitchCase]
  , else_ :: Maybe FlowDirective
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "else_" -> "else"
      x       -> x
  } ''SwitchCfg)

data WaitCfg = WaitCfg
  { for   :: Maybe Duration
  , until :: Maybe RuntimeExpression
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''WaitCfg)

data RaiseCfg = RaiseCfg
  { error :: Text
  , data_ :: Maybe Value
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "data_" -> "data"
      x       -> x
  } ''RaiseCfg)
