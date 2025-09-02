{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE StrictData #-}

module Serverless.Workflow.V1.Expr where

import Data.Aeson
import Data.Text (Text)
import GHC.Generics (Generic)

newtype RuntimeExpression = RuntimeExpression {unExpr :: Text}
  deriving stock (Show, Eq, Ord, Generic)
  deriving newtype (ToJSON, FromJSON)
