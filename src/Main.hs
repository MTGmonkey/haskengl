{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

-- IMPORTS --

import Graphics.UI.GLFW (Window)
import Relude
import Relude.Monad (forever)

import IO
import Transforms
import Types
import Update

-- MAIN --

main :: IO ()
main =
  do
    (window, objects) <- openWindow "window :)"
    _ <- loop window objects update view model
    return ()

loop
  :: Window
  -> DisplayableObjects
  -> (Model -> Model)
  -> (Window -> DisplayableObjects -> Model -> IO ())
  -> Model -> IO Model
loop window objects update view model =
  do
    let model = update model
    view window objects model
    loop window objects update view model
