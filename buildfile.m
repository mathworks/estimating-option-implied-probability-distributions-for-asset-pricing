function plan = buildfile()
%buildfile Build file for the Estimating Option-Implied Probability 
% Distributions for Asset Pricing toolbox.

% Copyright 2015-2026 The MathWorks, Inc.

% Define the build plan.
plan = buildplan( localfunctions() );

% Folders of interest.
prj = plan.RootFolder;
tbx = fullfile( prj, "tbx" );
code = fullfile( tbx, tbxname() );
tests = fullfile( prj, "tests" );

% Package the toolbox by default.
plan.DefaultTasks = "package";

% Add the clean task.
plan("clean") = matlab.buildtool.tasks.CleanTask();

% Add the check task group.
plan("check:code") = matlab.buildtool.tasks.CodeIssuesTask( prj, ...
    "IncludeSubfolders", true, ...
    "Configuration", "factory", ...    
    "Description", ...
    "Assert that there are no code issues in the project.", ...
    "ErrorThreshold", 0, ...
    "WarningThreshold", 0, ...
    "InfoThreshold", 0 );

plan("check:project") = matlab.buildtool.Task( ...
    "Description", "Run MATLAB project checks", ...
    "Actions", @checkProject, ...
    "Inputs", prj );

% Add a test task.
plan("test") = matlab.buildtool.tasks.TestTask( tests, ...
    "Strict", true, ...
    "Description", "Assert that all project tests pass.", ...
    "SourceFiles", code, ...
    "Dependencies", "check" );

% Add a task to export the main script as a PDF.
plan("doc") = matlab.buildtool.Task( ...
    "Dependencies", "test", ...
    "Description", "Export the main script as a PDF.", ...
    "Inputs", fullfile( code, "DistributionsForAssetPricing.m" ), ...
    "Outputs", fullfile( code, "DistributionsForAssetPricing.pdf" ), ...
    "Actions", @exportPDF );

% Add the package task.
plan("package") = matlab.buildtool.tasks.PackageTask( ...
    "Option_Implied_Prices", ...
    "Dependencies", "doc" );
plan("package").Actions(end+1) = @versionPackage;

end % buildfile

function name = tbxname()
%TBXNAME Toolbox short name.

name = "optionImpliedPrices";

end % tbxname

function checkProject( ~ )
%CHECKPROJECT Identify and report any project issues.

% Update the project dependencies.
prj = currentProject();
prj.updateDependencies();

% Run the checks.
checkResults = table( prj.runChecks() );

% Log any failed checks.
passed = checkResults.Passed;
notPassed = ~passed;
if any( notPassed )
    disp( checkResults(notPassed, :) )
else
    fprintf( 1, "** All project checks passed.\n\n" )
end % if

% Check that all checks have passed.
assert( all( passed ), ...
    "buildfile:checkProject:ProjectCheckFailed", ...
    "At least one project check has failed. " + ...
    "Resolve the failure(s) shown above to continue." )    

end % checkProject

function exportPDF( context )
%EXPORTPDF Generate a PDF version of the main example script.

% Define the task inputs and output.
task = context.Task;
docIn = task.Inputs.Path;
docOut = task.Outputs.Path;

% Export the script to PDF.
export( docIn, docOut, ...
    "Format", "pdf", ...
    "Run", true );

end % exportPDF

function versionPackage( ~ )
%VERSIONPACKAGE Ensure consistency between version sources.

v = ver( tbxname() );
versionName = v(1).Name;
versionString = v(1).Version;

% Check package version for consistency.
toml = string( splitlines( fileread( "matlab.toml" ) ) );
versionLine = toml(startsWith( toml, "version = " ));
tomlVersion = strip( extractAfter( versionLine, "version = " ), ...
    "both", """" );
assert( versionString == tomlVersion, ...
    "buildfile:versionPackage:VersionPackageMismatch", ...
    "%s version %s (from Contents.m) does not " + ...
    "match the package version %s (in matlab.toml).", ...
    versionName, versionString, tomlVersion )

% Check version and tag compatibility for release.
if strcmp( getenv( "GITHUB_ACTIONS" ), "true" )    
    ref = string( getenv( "GITHUB_REF" ) );
    gitTagNumber = extractAfter( ref, "refs/tags/v" );
    assert( versionString == gitTagNumber, ...
        "buildfile:versionPackage:VersionTagMismatch", ...
        "%s package version %s (from Contents.m) does not " + ...
        "match the current Git tag number (%s).", ...
        versionName, versionString, gitTagNumber )    
end % if

end % versionPackage