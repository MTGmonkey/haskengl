{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module Transforms (displayableObjectFromTriangles) where

-- IMPORTS --

import qualified Graphics.Rendering.OpenGL as GL
import Graphics.Rendering.OpenGL (($=))

import Relude

import IO
import Types

displayableObjectFromTriangles :: [Triangle] -> GL.GLuint -> IO DisplayableObject
displayableObjectFromTriangles triangles attribLocation = do
  let array = [ pointToVertex p | (Triangle a b c) <- triangles, p <- [a, b, c] ]
  glArray <- GL.genObjectName
  GL.bindVertexArrayObject $= Just glArray
  return $ DisplayableObject
             glArray
             0
             (fromIntegral $ length array)
             4
             (GL.AttribLocation attribLocation)
             GL.Triangles

pointToVertex :: Point -> GL.Vertex4 GL.GLfloat
pointToVertex (Point x y z k) = GL.Vertex4 x y z k
