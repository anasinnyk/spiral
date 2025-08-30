{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Use where

import Data.Aeson.TH
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Auth
import Serverless.Workflow.V1.Errors
import Serverless.Workflow.V1.Time

data RetryPolicy = RetryPolicy { attempts :: Maybe Int }
  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''RetryPolicy)

data Catalog = Catalog { uri :: Text }
  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Catalog)

data Use = Use
  { authentications :: Maybe (Map Text AuthenticationPolicy)
  , errors          :: Maybe (Map Text ErrorDef)
  , retries         :: Maybe (Map Text RetryPolicy)
  , timeouts        :: Maybe (Map Text Timeout)
  , catalogs        :: Maybe (Map Text Catalog)
  } deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''Use)
