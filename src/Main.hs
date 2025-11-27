{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

-- IMPORTS --

import Graphics.UI.GLFW (Window)
import IO (Descriptor, openWindow, view)
import Model (Model, model)
import Relude
import Relude.Monad (forever)
import Update (update)

-- MAIN --

main :: IO ()
main =
  do
    (window, descriptor) <- openWindow "window :)"
    putTextLn "has window"
    _ <- loop window descriptor update view model
    return ()

loop
  :: Window
  -> Descriptor
  -> (Model -> Model)
  -> (Window -> Descriptor -> Model -> IO ())
  -> Model -> IO Model
loop window descriptor update view model =
  do
    let model = update model
    view window descriptor model
    loop window descriptor update view model
