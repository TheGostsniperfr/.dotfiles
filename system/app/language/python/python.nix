{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    (python3.withPackages (ps: with ps; [
      pip
      jupyter-core
      numpy
      scipy
      matplotlib
      scikit-learn
      scikit-image
      
      pyside6
      requests
      python-dotenv
    ]))

    # OpenCV runtime deps
    libGL
    libGLU
    libX11
    libXext
    libXrender
    libXinerama
    libXcursor
    libXi
    glib        

    stdenv.cc.cc.lib
  ];
}
