{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Update (update) where

-- IMPORTS --

import Relude

import Types

-- UPDATE --

update :: Model -> Model
update model =
  model
