{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Update (update) where

-- IMPORTS --

import Model
import Relude

-- UPDATE --

update :: Model -> Model
update model =
  model
