classdef tDistributionsForAssetPricing < matlab.unittest.TestCase
    %TDISTRIBUTIONSFORASSETPRICING Check the main example script.

    methods ( Test )

        function tScriptIsWarningFree( testCase )

            f = @() runScript();
            testCase.verifyWarningFree( f, ...
                "The main example script was not warning-free." )            

        end % tScriptIsWarningFree

    end % methods ( Test )

end % classdef

function runScript()

run( "../tbx/optionImpliedPrices/DistributionsForAssetPricing" )

end % runScript