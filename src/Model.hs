{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Model (Model, model) where

-- IMPORTS --

import Relude

-- TYPES --

data Model = Model
               { counter :: Integer
               }

-- DEFAULTS --
model = Model
          { counter = 0
          }
