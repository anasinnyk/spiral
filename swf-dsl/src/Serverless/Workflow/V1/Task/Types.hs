{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Task.Types where

import Control.Applicative (asum)
import Data.Aeson
import Data.Aeson.Types (Parser)
import Data.Map.Strict (Map)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Common
import Serverless.Workflow.V1.Expr
import Serverless.Workflow.V1.Task.Base
import Serverless.Workflow.V1.Task.Call
import Serverless.Workflow.V1.Task.Control
import Serverless.Workflow.V1.Task.Flow
import Serverless.Workflow.V1.Events

data ForCfg = ForCfg
  { in_      :: RuntimeExpression
  , do_      :: [Named Task]
  , parallel :: Maybe Bool
  } deriving (Show, Eq, Generic)

instance ToJSON ForCfg where
  toJSON ForCfg{..} = object $
    [ "in" .= in_, "do" .= do_ ] <> maybe [] (\x -> ["parallel" .= x]) parallel
instance FromJSON ForCfg where
  parseJSON = withObject "ForCfg" $ \o ->
    ForCfg <$> o .: "in" <*> o .: "do" <*> o .:? "parallel"

data ListenCfg = ListenCfg
  { to     :: EventConsumptionStrategy
  , read   :: Maybe String
  } deriving (Show, Eq, Generic)

instance ToJSON ListenCfg where
  toJSON ListenCfg{..} = object $ ["to" .= to] <> maybe [] (\x -> ["read" .= x]) read
instance FromJSON ListenCfg where
  parseJSON = withObject "ListenCfg" $ \o ->
    ListenCfg <$> o .: "to" <*> o .:? "read"

data TryCatch = TryCatch
  { try    :: [Named Task]
  , catch  :: Maybe [Named Task]
  , finally:: Maybe [Named Task]
  } deriving (Show, Eq, Generic)

instance ToJSON TryCatch where
  toJSON TryCatch{..} = object $
    ["try" .= try] <>
    maybe [] (\x -> ["catch"  .= x]) catch  <>
    maybe [] (\x -> ["finally".= x]) finally
instance FromJSON TryCatch where
  parseJSON = withObject "TryCatch" $ \o ->
    TryCatch <$> o .: "try" <*> o .:? "catch" <*> o .:? "finally"

data Task
  = TaskCall    TaskBase Call
  | TaskDo      TaskBase [Named Task]
  | TaskFork    TaskBase [Named Task]
  | TaskEmit    TaskBase EmitCfg
  | TaskFor     TaskBase ForCfg
  | TaskListen  TaskBase ListenCfg
  | TaskRaise   TaskBase RaiseCfg
  | TaskRun     TaskBase RunCfg
  | TaskSet     TaskBase SetCfg
  | TaskSwitch  TaskBase SwitchCfg
  | TaskTry     TaskBase TryCatch
  | TaskWait    TaskBase WaitCfg
  deriving (Show, Eq, Generic)

instance ToJSON Task where
  toJSON = \case
    TaskCall   b c   -> merge (toJSON b) (toJSON c)
    TaskDo     b xs  -> merge (toJSON b) (object ["do"     .= xs])
    TaskFork   b xs  -> merge (toJSON b) (object ["fork"   .= xs])
    TaskEmit   b e   -> merge (toJSON b) (object ["emit"   .= e])
    TaskFor    b f   -> merge (toJSON b) (object ["for"    .= f])
    TaskListen b l   -> merge (toJSON b) (object ["listen" .= l])
    TaskRaise  b r   -> merge (toJSON b) (object ["raise"  .= r])
    TaskRun    b r   -> merge (toJSON b) (object ["run"    .= r])
    TaskSet    b v   -> merge (toJSON b) (object ["set"    .= v])
    TaskSwitch b s   -> merge (toJSON b) (object ["switch" .= s])
    TaskTry    b t   -> merge (toJSON b) (object ["try"    .= t])
    TaskWait   b w   -> merge (toJSON b) (object ["wait"   .= w])
    where
      merge (Object a) (Object b) = Object (a <> b)
      merge _ _ = Prelude.error "invalid task merge"

instance FromJSON Task where
  parseJSON = withObject "Task" $ \o -> do
    base <- parseJSON (Object o)
    asum
      [ TaskCall   base <$> parseJSON (Object o)
      , TaskDo     base <$> o .: "do"
      , TaskFork   base <$> o .: "fork"
      , TaskEmit   base <$> o .: "emit"
      , TaskFor    base <$> o .: "for"
      , TaskListen base <$> o .: "listen"
      , TaskRaise  base <$> o .: "raise"
      , TaskRun    base <$> o .: "run"
      , TaskSet    base <$> o .: "set"
      , TaskSwitch base <$> o .: "switch"
      , TaskTry    base <$> parseJSON (Object o)
      , TaskWait   base <$> o .: "wait"
      ]
