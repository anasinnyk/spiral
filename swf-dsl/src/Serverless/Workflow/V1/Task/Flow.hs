{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Task.Flow where

import Data.Aeson
import Data.Aeson.TH
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Events
import Serverless.Workflow.V1.Expr
import Serverless.Workflow.V1.Time

$(pure []) -- keep TH happy without warnings

data EmitCfg = EmitCfg
  { event :: EventProperties
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''EmitCfg)

data ContainerLifetime = ContainerLifetime
  { cleanup :: Text
  , after   :: Maybe Duration
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''ContainerLifetime)

data Container = Container
  { image       :: Text
  , name        :: Maybe RuntimeExpression
  , command     :: Maybe Text
  , environment :: Maybe (Map Text Value)
  , lifetime    :: Maybe ContainerLifetime
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Container)

data Script = Script
  { language    :: Text
  , code        :: Maybe Text
  , source      :: Maybe Text
  , arguments   :: Maybe (Map Text Value)
  , environment :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Script)

data Shell = Shell
  { command     :: Text
  , arguments   :: Maybe (Map Text Value)
  , environment :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Shell)

data RunCfg = RunCfg
  { await     :: Maybe Bool
  , return_   :: Maybe Text
  , container :: Maybe Container
  , script    :: Maybe Script
  , shell     :: Maybe Shell
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions
  { omitNothingFields = True
  , fieldLabelModifier = \case
      "return_" -> "return"
      x         -> x
  } ''RunCfg)

data SetCfg = SetCfg
  { value :: Value
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''SetCfg)
