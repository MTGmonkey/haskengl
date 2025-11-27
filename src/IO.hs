{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module IO (Descriptor, openWindow, shutdownWindow, view) where

-- IMPORTS --

import qualified Graphics.Rendering.OpenGL as GL
import Graphics.Rendering.OpenGL (($=))
import qualified Graphics.UI.GLFW as GLFW

import Control.Exception
import Control.Monad
import Foreign.Ptr
import Foreign.Marshal.Array
import Foreign.Storable

import LoadShaders
import Relude
import Model

-- VIEW --

view :: GLFW.Window -> Descriptor -> Model -> IO ()
view window descriptor@(Descriptor vertices firstIndex numVertices) model = do
  GL.clearColor $= GL.Color4 1 0 1 1
  GL.clear [GL.ColorBuffer]
  GL.bindVertexArrayObject $= Just vertices
  GL.drawArrays GL.Triangles firstIndex numVertices
  GLFW.swapBuffers window
  GLFW.pollEvents

-- SHADER STUFF --

data Descriptor =
  Descriptor
    GL.VertexArrayObject
    GL.ArrayIndex
    GL.NumArrayIndices

-- INIT RENDERER --

bufferOffset :: Integral a => a -> Ptr b
bufferOffset integral = plusPtr nullPtr $ fromIntegral integral

initResources :: IO Descriptor
initResources = do

  -- vertices array
  verticesGLArray <- GL.genObjectName
  GL.bindVertexArrayObject $= Just verticesGLArray
  let 
    verticesArray =
      [ GL.Vertex2 0.9 0.9
      , GL.Vertex2 0.9 (-0.85)
      , GL.Vertex2 (-0.85) 0.9
      , GL.Vertex2 (-0.9) (-0.9)
      , GL.Vertex2 (-0.9) 0.85
      , GL.Vertex2 0.85 (-0.9)
      ] :: [GL.Vertex2 GL.GLfloat]
    numVertices = length verticesArray
  vertexBuffer <- GL.genObjectName
  GL.bindBuffer GL.ArrayBuffer $= Just vertexBuffer
  withArray verticesArray $ \ptr -> do
    let
      size
        = fromIntegral
        $ (*)
          numVertices
          $ sizeOf
            $ case viaNonEmpty head verticesArray of
                Nothing -> (GL.Vertex2 0 0) :: (GL.Vertex2 GL.GLfloat)
                Just a -> a
    GL.bufferData GL.ArrayBuffer $= (size, ptr, GL.StaticDraw)
  let
    firstIndex = 0
    vPosition = GL.AttribLocation 0
  GL.vertexAttribPointer vPosition $=
    (GL.ToFloat, GL.VertexArrayDescriptor 2 GL.Float 0 (bufferOffset firstIndex))
  GL.vertexAttribArray vPosition $= GL.Enabled

  -- colors array

  let
    rgba =
      [ GL.Color4 1.0 0.0 0.0 1.0
      , GL.Color4 0.0 1.0 0.0 1.0
      , GL.Color4 0.0 0.0 1.0 1.0
      , GL.Color4 1.0 0.0 0.0 1.0
      , GL.Color4 0.0 1.0 0.0 1.0
      , GL.Color4 0.0 0.0 1.0 1.0
      ] :: [GL.Color4 GL.GLfloat]
  colorBuffer <- GL.genObjectName
  GL.bindBuffer GL.ArrayBuffer $= Just colorBuffer
  withArray rgba $ \ptr -> do
    let
      size
        = fromIntegral
        $ (*)
          numVertices
          $ sizeOf
            $ case viaNonEmpty head rgba of
                Nothing ->
                  (GL.Color4 0.0 0.0 0.0 0.0) :: (GL.Color4 GL.GLfloat)
                Just a ->
                  a
    GL.bufferData GL.ArrayBuffer $= (size, ptr, GL.StaticDraw)
  let
    firstIndex = 0
    vPosition = GL.AttribLocation 1
  GL.vertexAttribPointer vPosition $=
    (GL.ToFloat, GL.VertexArrayDescriptor 4 GL.Float 0 (bufferOffset firstIndex))
  GL.vertexAttribArray vPosition $= GL.Enabled

  program <- loadShaders
    [ ShaderInfo GL.VertexShader (FileSource "vert.glsl")
    , ShaderInfo GL.FragmentShader (FileSource "frag.glsl")
    ]
  GL.currentProgram $= Just program

  return $ Descriptor verticesGLArray firstIndex $ fromIntegral numVertices

-- INPUT --

keyPressed :: GLFW.KeyCallback
keyPressed window GLFW.Key'Escape _ GLFW.KeyState'Pressed _ = shutdownWindow window
keyPressed _ _ _ _ _ = return ()

-- WINDOW --

openWindow :: String -> IO (GLFW.Window, Descriptor)
openWindow
  title
  = do
    GLFW.init
    GLFW.defaultWindowHints
    GLFW.windowHint (GLFW.WindowHint'ContextVersionMajor 4)
    GLFW.windowHint (GLFW.WindowHint'ContextVersionMinor 5)
    GLFW.windowHint (GLFW.WindowHint'OpenGLProfile GLFW.OpenGLProfile'Core)
    monitor <- GLFW.getPrimaryMonitor

    -- get an error n ur cooked. TODO graceful failure here
    Just window <- GLFW.createWindow 256 256 title monitor Nothing

    GLFW.makeContextCurrent (Just window)
    GLFW.setWindowCloseCallback window (Just shutdownWindow)
    GLFW.setWindowSizeCallback window (Just resizeWindow)
    GLFW.setKeyCallback window (Just keyPressed)
    descriptor <- initResources
    return (window, descriptor)

shutdownWindow :: GLFW.WindowCloseCallback
shutdownWindow window =
  do
    closeWindow window
    _ <- exitSuccess
    return ()

resizeWindow :: GLFW.WindowSizeCallback
resizeWindow _ w h =
  do
    GL.viewport $= (GL.Position 0 0, GL.Size (fromIntegral w) (fromIntegral h))
    GL.matrixMode $= GL.Projection
    GL.loadIdentity
    GL.ortho2D 0 (realToFrac w) (realToFrac h) 0

closeWindow :: GLFW.Window -> IO ()
closeWindow window =
  do
    GLFW.destroyWindow window
    GLFW.terminate
