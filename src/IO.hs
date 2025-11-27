{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE OverloadedStrings #-}

module IO (openWindow, shutdownWindow, view) where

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
import Types

-- VIEW --

backgroundColor :: GL.Color4 GL.GLfloat
backgroundColor = GL.Color4 0 0 0 1

view :: GLFW.Window -> DisplayableObjects -> Model -> IO ()
view window objects model = do
  GL.clearColor $= backgroundColor
  GL.clear [GL.ColorBuffer]
  displayObjects window objects
  GLFW.swapBuffers window
  GLFW.pollEvents

-- SHADER STUFF --

displayObjects :: GLFW.Window -> DisplayableObjects -> IO (DisplayableObjects)
displayObjects _ [] = return []
displayObjects window ((DisplayableObject vertices firstIndex numVertices _ _ primitiveMode):objects) = do
  GL.bindVertexArrayObject $= Just vertices
  GL.drawArrays primitiveMode firstIndex numVertices
  displayObjects window objects

-- INIT RENDERER --

bufferOffset :: Integral a => a -> Ptr b
bufferOffset integral = plusPtr nullPtr $ fromIntegral integral

verticesArray :: [GL.Vertex2 GL.GLfloat]
verticesArray =
  [ GL.Vertex2 0.9 0.9
  , GL.Vertex2 0.5 0.9
  , GL.Vertex2 0.9 0.5
  , GL.Vertex2 0.5 0.5
  , GL.Vertex2 0.9 0.0
  , GL.Vertex2 0.5 0.0
  ]

generateRGBA :: Int -> [GL.Color4 GL.GLfloat]
generateRGBA i =
  take i $ cycle rgba

rgba :: [GL.Color4 GL.GLfloat]
rgba =
  [ GL.Color4 1.0 0.0 0.0 1.0
  , GL.Color4 0.0 1.0 0.0 1.0
  , GL.Color4 0.0 0.0 1.0 1.0
  ]

sizeOfArray :: (Storable a, Num b) => [a] -> b
sizeOfArray [] = 0
sizeOfArray (x:xs) = fromIntegral $ (*) ( 1 + length xs) $ sizeOf x

makeBuffer :: Storable (a GL.GLfloat) => [a GL.GLfloat] -> GL.NumComponents -> GL.GLuint -> IO ()
makeBuffer array numComponents attributeLocation = do
  let vPosition = GL.AttribLocation attributeLocation
  buffer <- GL.genObjectName
  GL.bindBuffer GL.ArrayBuffer $= Just buffer
  withArray array $ \ptr ->
    GL.bufferData GL.ArrayBuffer $= (sizeOfArray array, ptr, GL.StaticDraw)
  GL.vertexAttribPointer vPosition $=
    (GL.ToFloat, GL.VertexArrayDescriptor numComponents GL.Float 0 (bufferOffset 0))
  GL.vertexAttribArray vPosition $= GL.Enabled

initResources :: IO DisplayableObject
initResources = do
  -- vertices array
  verticesGLArray <- GL.genObjectName
  GL.bindVertexArrayObject $= Just verticesGLArray
  let verticesObject = DisplayableObject
                         verticesGLArray
                         0
                         (fromIntegral $ length verticesArray)
                         2
                         (GL.AttribLocation 0)
                         GL.TriangleStrip

  makeBuffer verticesArray 2 0
  makeBuffer (generateRGBA $ length verticesArray) 4 1
  
  -- load shaders
  program <- loadShaders
    [ ShaderInfo GL.VertexShader (FileSource "vert.glsl")
    , ShaderInfo GL.FragmentShader (FileSource "frag.glsl")
    ]
  GL.currentProgram $= Just program

  -- return descriptor for vertices array
  return verticesObject

-- INPUT --

keyPressed :: GLFW.KeyCallback
keyPressed window GLFW.Key'Escape _ GLFW.KeyState'Pressed _ = shutdownWindow window
keyPressed _ _ _ _ _ = return ()

-- WINDOW --

openWindow :: String -> IO (GLFW.Window, DisplayableObjects)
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
    object <- initResources
    return (window, [object])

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
