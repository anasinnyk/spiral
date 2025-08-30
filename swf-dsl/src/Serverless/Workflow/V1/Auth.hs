{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Auth where

import Control.Applicative ((<|>))
import Data.Aeson
import Data.Aeson.TH
import Data.Text (Text)
import GHC.Generics (Generic)

data BasicAuth  = BasicAuth  { username :: Text, password :: Text } deriving (Show, Eq, Generic)
data BearerAuth = BearerAuth { token    :: Text }                  deriving (Show, Eq, Generic)
$(deriveJSON defaultOptions{omitNothingFields=True} ''BasicAuth)
$(deriveJSON defaultOptions{omitNothingFields=True} ''BearerAuth)

data AuthenticationPolicy
  = AuthBasic  BasicAuth
  | AuthBearer BearerAuth
  deriving (Show, Eq, Generic)

instance ToJSON AuthenticationPolicy where
  toJSON (AuthBasic  x) = object ["basic"  .= x]
  toJSON (AuthBearer x) = object ["bearer" .= x]

instance FromJSON AuthenticationPolicy where
  parseJSON = withObject "AuthenticationPolicy" $ \o ->
    (AuthBasic  <$> o .: "basic")  <|>
    (AuthBearer <$> o .: "bearer")

data ReferenceableAuthenticationPolicy
  = AuthRef { use :: Text }
  | AuthDef AuthenticationPolicy
  deriving (Show, Eq, Generic)

instance ToJSON ReferenceableAuthenticationPolicy where
  toJSON (AuthRef u) = object ["use" .= u]
  toJSON (AuthDef p) = toJSON p

instance FromJSON ReferenceableAuthenticationPolicy where
  parseJSON v =
    (AuthDef <$> parseJSON v) <|>
    (withObject "AuthRef" (\o -> AuthRef <$> o .: "use") v)
