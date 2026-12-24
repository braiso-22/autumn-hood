# Genera el farolillo de mano, vacio: blender -b --python fuentes/farolillo/de_mano.py -- carpeta_de_salida
# El mismo farol de los caminos (farolillo.py), con asa y sin luz: por el cristal se ve la mecha seca. Se apoya en z=0
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forma import *
farolillo(); exporta('farolillo_de_mano')
