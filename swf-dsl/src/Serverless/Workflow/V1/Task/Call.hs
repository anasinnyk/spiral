{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE StrictData #-}
module Serverless.Workflow.V1.Task.Call where

import Data.Aeson
import Data.Aeson.Types (Parser)
import Data.Map.Strict (Map)
import Data.Text (Text)
import GHC.Generics (Generic)
import Serverless.Workflow.V1.Auth
import Serverless.Workflow.V1.Endpoint

data HTTPArguments = HTTPArguments
  { method         :: Text
  , endpoint       :: Endpoint
  , headers        :: Maybe (Map Text Text)
  , query          :: Maybe (Map Text Text)
  , body           :: Maybe Value
  , output         :: Maybe Text
  , redirect       :: Maybe Bool
  , authentication :: Maybe ReferenceableAuthenticationPolicy
  } deriving (Show, Eq, Generic)

instance ToJSON HTTPArguments where
  toJSON HTTPArguments{..} = object $
    [ "method"   .= method
    , "endpoint" .= endpoint
    ] <>
    maybe [] (\x -> ["headers" .= x])        headers <>
    maybe [] (\x -> ["query"   .= x])        query   <>
    maybe [] (\x -> ["body"    .= x])        body    <>
    maybe [] (\x -> ["output"  .= x])        output  <>
    maybe [] (\x -> ["redirect".= x])        redirect<>
    maybe [] (\x -> ["authentication" .= x]) authentication

instance FromJSON HTTPArguments where
  parseJSON = withObject "HTTPArguments" $ \o ->
    HTTPArguments <$> o .:  "method"
                  <*> o .:  "endpoint"
                  <*> o .:? "headers"
                  <*> o .:? "query"
                  <*> o .:? "body"
                  <*> o .:? "output"
                  <*> o .:? "redirect"
                  <*> o .:? "authentication"

data GRPCService = GRPCService
  { name           :: Text
  , host           :: Text
  , port           :: Maybe Int
  , authentication :: Maybe ReferenceableAuthenticationPolicy
  } deriving (Show, Eq, Generic)

instance ToJSON GRPCService where
  toJSON GRPCService{..} = object $
    [ "name" .= name, "host" .= host ] <>
    maybe [] (\x -> ["port" .= x]) port <>
    maybe [] (\x -> ["authentication" .= x]) authentication

instance FromJSON GRPCService where
  parseJSON = withObject "GRPCService" $ \o ->
    GRPCService <$> o .: "name" <*> o .: "host" <*> o .:? "port" <*> o .:? "authentication"

data GRPCArguments = GRPCArguments
  { proto     :: ExternalResource
  , service   :: GRPCService
  , method    :: Text
  , arguments :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)

instance ToJSON GRPCArguments where
  toJSON GRPCArguments{..} = object $
    [ "proto" .= proto
    , "service" .= service
    , "method" .= method
    ] <> maybe [] (\x -> ["arguments" .= x]) arguments

instance FromJSON GRPCArguments where
  parseJSON = withObject "GRPCArguments" $ \o ->
    GRPCArguments <$> o .: "proto" <*> o .: "service" <*> o .: "method" <*> o .:? "arguments"

data OpenAPIArguments = OpenAPIArguments
  { document       :: ExternalResource
  , operationId    :: Text
  , parameters     :: Maybe (Map Text Value)
  , requestBody    :: Maybe Value
  , authentication :: Maybe ReferenceableAuthenticationPolicy
  } deriving (Show, Eq, Generic)

instance ToJSON OpenAPIArguments where
  toJSON OpenAPIArguments{..} = object $
    [ "document" .= document
    , "operationId" .= operationId
    ] <>
    maybe [] (\x -> ["parameters" .= x])     parameters <>
    maybe [] (\x -> ["requestBody" .= x])    requestBody <>
    maybe [] (\x -> ["authentication" .= x]) authentication

instance FromJSON OpenAPIArguments where
  parseJSON = withObject "OpenAPIArguments" $ \o ->
    OpenAPIArguments <$> o .: "document"
                     <*> o .: "operationId"
                     <*> o .:? "parameters"
                     <*> o .:? "requestBody"
                     <*> o .:? "authentication"

data AsyncApiServer = AsyncApiServer
  { name      :: Text
  , variables :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)

instance ToJSON AsyncApiServer where
  toJSON AsyncApiServer{..} = object $
    ["name" .= name] <> maybe [] (\x -> ["variables" .= x]) variables

instance FromJSON AsyncApiServer where
  parseJSON = withObject "AsyncApiServer" $ \o ->
    AsyncApiServer <$> o .: "name" <*> o .:? "variables"

data AsyncApiOutboundMessage = AsyncApiOutboundMessage
  { payload :: Maybe Value
  , headers :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)

instance ToJSON AsyncApiOutboundMessage where
  toJSON AsyncApiOutboundMessage{..} = object $
    maybe [] (\x -> ["payload" .= x]) payload <>
    maybe [] (\x -> ["headers" .= x]) headers

instance FromJSON AsyncApiOutboundMessage where
  parseJSON = withObject "AsyncApiOutboundMessage" $ \o ->
    AsyncApiOutboundMessage <$> o .:? "payload" <*> o .:? "headers"

type AsyncApiInboundMessage = AsyncApiOutboundMessage

data AsyncApiSubscription = AsyncApiSubscription
  { filter        :: Maybe Text
  , correlationId :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON AsyncApiSubscription where
  toJSON AsyncApiSubscription{..} = object $
    maybe [] (\x -> ["filter" .= x]) filter <>
    maybe [] (\x -> ["correlationId" .= x]) correlationId

instance FromJSON AsyncApiSubscription where
  parseJSON = withObject "AsyncApiSubscription" $ \o ->
    AsyncApiSubscription <$> o .:? "filter" <*> o .:? "correlationId"

data AsyncAPIArguments = AsyncAPIArguments
  { document       :: ExternalResource
  , channel        :: Maybe Text
  , operation      :: Maybe Text
  , server         :: Maybe AsyncApiServer
  , protocol       :: Maybe Text
  , message        :: Maybe AsyncApiOutboundMessage
  , subscription   :: Maybe AsyncApiSubscription
  , authentication :: Maybe ReferenceableAuthenticationPolicy
  } deriving (Show, Eq, Generic)

instance ToJSON AsyncAPIArguments where
  toJSON AsyncAPIArguments{..} = object $
    ["document" .= document] <>
    maybe [] (\x -> ["channel"      .= x]) channel      <>
    maybe [] (\x -> ["operation"    .= x]) operation    <>
    maybe [] (\x -> ["server"       .= x]) server       <>
    maybe [] (\x -> ["protocol"     .= x]) protocol     <>
    maybe [] (\x -> ["message"      .= x]) message      <>
    maybe [] (\x -> ["subscription" .= x]) subscription <>
    maybe [] (\x -> ["authentication" .= x]) authentication

instance FromJSON AsyncAPIArguments where
  parseJSON = withObject "AsyncAPIArguments" $ \o ->
    AsyncAPIArguments <$> o .: "document"
                      <*> o .:? "channel"
                      <*> o .:? "operation"
                      <*> o .:? "server"
                      <*> o .:? "protocol"
                      <*> o .:? "message"
                      <*> o .:? "subscription"
                      <*> o .:? "authentication"

data A2AArguments = A2AArguments
  { agentCard  :: Maybe ExternalResource
  , server     :: Maybe Endpoint
  , method     :: Text
  , parameters :: Maybe Value
  } deriving (Show, Eq, Generic)

instance ToJSON A2AArguments where
  toJSON A2AArguments{..} = object $
    ["method" .= method] <>
    maybe [] (\x -> ["agentCard"  .= x]) agentCard  <>
    maybe [] (\x -> ["server"     .= x]) server     <>
    maybe [] (\x -> ["parameters" .= x]) parameters

instance FromJSON A2AArguments where
  parseJSON = withObject "A2AArguments" $ \o ->
    A2AArguments <$> o .:? "agentCard" <*> o .:? "server" <*> o .: "method" <*> o .:? "parameters"

data Call
  = CallHTTP     HTTPArguments
  | CallGRPC     GRPCArguments
  | CallOpenAPI  OpenAPIArguments
  | CallAsyncAPI AsyncAPIArguments
  | CallA2A      A2AArguments
  | CallFunction Text (Maybe (Map Text Value))
  deriving (Show, Eq, Generic)

instance ToJSON Call where
  toJSON = \case
    CallHTTP a     -> object ["call" .= String "http"    , "with" .= a]
    CallGRPC a     -> object ["call" .= String "grpc"    , "with" .= a]
    CallOpenAPI a  -> object ["call" .= String "openapi" , "with" .= a]
    CallAsyncAPI a -> object ["call" .= String "asyncapi", "with" .= a]
    CallA2A a      -> object ["call" .= String "a2a"     , "with" .= a]
    CallFunction n w -> object $ ["call" .= n] <> maybe [] (\x -> ["with" .= x]) w

instance FromJSON Call where
  parseJSON = withObject "Call" $ \o -> do
    tag <- o .: "call"
    let with :: FromJSON a => Parser a
        with = o .: "with"
    case (tag :: Text) of
      "http"     -> CallHTTP     <$> with
      "grpc"     -> CallGRPC     <$> with
      "openapi"  -> CallOpenAPI  <$> with
      "asyncapi" -> CallAsyncAPI <$> with
      "a2a"      -> CallA2A      <$> with
      name       -> CallFunction name <$> o .:? "with"
