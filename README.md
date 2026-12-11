# DCRG-Matlab-Utilities
A collection of smaller MATLAB functions for shared collaboration across researchers

The intention of this toolbox is to:
- create a space to share smaller matlab functions/packages between researchers
- encourage a more informal sharing of matlab functions between researchers

As such the toolbox has 3 main directories:
- within the top level folder all function appear on the matlab path for easy access. Such common functions (like struct2csv) complement current MATLAB functions and have little chance of masking other functions.
 - the +dcrg namespace structure enables common functions to not 'bloat the MATLAB namespace, reducing the risk of 'function masking'. These function can be called like so `dcrg.signal.psd(X,Fs)` (which incidently is a function produce the power spectial density of an input X at a sampling frequency Fs - i.e. code I imagine everyone has there own varient of....)
 - the personal namespaces such as +fh. These just act as a convient place to store your own personal functions that you dont want to explicitly share with everyone else yet, but would like to access through your own code e.g. `fh.LoadRunNumber(1234)`

Many of the functions in this toolbox are currently just 'copy and pasted' from MATLAB's file exchange...

I'm not sure what this repository will turn into, and as such I've tried to make it as inviting and flexible as possible, so that people feel happy using/contributing to it. Adding examples for you additions would be great, as would unit test but they're not essential for now....

## Getting Started

- Install with [pim](https://github.com/DCRG-Bristol/pim), the package installer for MATLAB:
    - `pim install -u https://github.com/DCRG-Bristol/matlab-utilities.git`
    - or, to work on a local clone: `pim install -u <path/to/matlab-utilities>`
    - other packages can depend on it by adding `DCRG-Bristol/matlab-utilities` to their `requirements.txt`
- Or clone / download the repository and add the folder `tbx` to the path.

### Prerequisites

This product was developed in MATLAB 9.12 (2023a)

## Running Tests
 `tests/DcrgTest.m` has a few quick checks of the shared `dcrg` functions against known answers (rotation
 matrices, geometry helpers, the standard atmosphere, ...). With `tbx` on the path, type `runtests('tests/DcrgTest.m')`
 in the MATLAB Command Window. They run on every pull request on GitHub. Adding a test for your own function is
 welcome but not required.

 `tests/TestExamples.m` runs the scripts in the Examples folder that begin with 'example' (apart from ones that need
 the user to click on a plot, which are listed in the test).

## Releases

 The package name (used by pim) is on line 2 of `version.txt` and the version is on line 1. To release, run the
 'Increment Version' workflow from the Actions tab on your branch: it bumps the version and opens a pull request,
 and merging that pull request tags the release.

## Versioning

We use [SemVer](http://semver.org/) for versioning. For the versions available, see the [tags on this repository](https://github.com/farg-bristol/Matran/tags). 

## Authors
* **fh9g12**
