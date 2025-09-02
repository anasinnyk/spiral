{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE StrictData #-}
{-# LANGUAGE TemplateHaskell #-}

module Serverless.Workflow.V1.Workflow where

import Data.Aeson
import Data.Aeson.TH
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Common
import Serverless.Workflow.V1.Document
import Serverless.Workflow.V1.Task.Types
import Serverless.Workflow.V1.Time
import Serverless.Workflow.V1.Use

data Workflow = Workflow
  { document :: Document
  , use :: Maybe Use
  , do_ :: [Named Task]
  , timeout :: Maybe Timeout
  }
  deriving (Show, Eq, Generic)

$( deriveJSON
     defaultOptions
       { omitNothingFields = True
       , fieldLabelModifier = \case
           "do_" -> "do"
           x -> x
       }
     ''Workflow
 )
