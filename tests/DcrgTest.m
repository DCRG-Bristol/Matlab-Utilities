classdef DcrgTest < matlab.unittest.TestCase
    %DCRGTEST nominal checks of the shared dcrg functions against hand calculations
    %   These are deliberately light: each test is a known answer (or an identity) for a function other
    %   packages depend on. Add a test for anything you add to the +dcrg namespace if you can, but
    %   it is not required.

    properties (TestParameter)
        angle = {0, pi/6, pi/4, pi/2, pi, -pi/2, 3*pi/2, -pi, 2.5};
    end

    methods (Test)
        %% rotation matrices
        function RotationsMatchClosedForm(testCase,angle)
            c = cos(angle); s = sin(angle);
            testCase.verifyEqual(dcrg.rotx(angle),[1 0 0;0 c -s;0 s c],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.roty(angle),[c 0 s;0 1 0;-s 0 c],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.rotz(angle),[c -s 0;s c 0;0 0 1],AbsTol=1e-12);
        end
        function DegreeRotationsMatchRadians(testCase,angle)
            deg = rad2deg(angle);
            testCase.verifyEqual(dcrg.rotxd(deg),dcrg.rotx(angle),AbsTol=1e-12);
            testCase.verifyEqual(dcrg.rotyd(deg),dcrg.roty(angle),AbsTol=1e-12);
            testCase.verifyEqual(dcrg.rotzd(deg),dcrg.rotz(angle),AbsTol=1e-12);
        end
        function RotationsAreProper(testCase,angle)
            for f = {@dcrg.rotx,@dcrg.roty,@dcrg.rotz,@dcrg.rotxd,@dcrg.rotyd,@dcrg.rotzd}
                R = f{1}(angle);
                testCase.verifyEqual(R'*R,eye(3),AbsTol=1e-12);
                testCase.verifyEqual(det(R),1,AbsTol=1e-12);
            end
        end
        function RightHandRule(testCase)
            % +90 degrees about an axis takes the next axis (x->y->z->x) onto the one after it
            testCase.verifyEqual(dcrg.rotz(pi/2)*[1;0;0],[0;1;0],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.rotx(pi/2)*[0;1;0],[0;0;1],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.roty(pi/2)*[0;0;1],[1;0;0],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.rotzd(90)*[1;0;0],[0;1;0],AbsTol=1e-12);
        end
        function ArrayOfAnglesGivesPages(testCase)
            ang = [0 pi/3 pi/2];
            for f = {@dcrg.rotx,@dcrg.roty,@dcrg.rotz}
                R = f{1}(ang);
                testCase.verifySize(R,[3 3 3]);
                for i = 1:numel(ang)
                    testCase.verifyEqual(R(:,:,i),f{1}(ang(i)),AbsTol=1e-12);
                end
            end
            Rd = dcrg.rotzd([0 30 90]);
            testCase.verifyEqual(Rd(:,:,2),dcrg.rotz(pi/6),AbsTol=1e-12);
        end
        %% geometry
        function RodriguesAboutAxes(testCase)
            testCase.verifyEqual(dcrg.geom.Rodrigues([0;0;1],pi/2),dcrg.rotz(pi/2),AbsTol=1e-12);
            testCase.verifyEqual(dcrg.geom.Rodrigues([1;0;0],0.7),dcrg.rotx(0.7),AbsTol=1e-12);
            testCase.verifyEqual(dcrg.geom.Rodrigues([0;0;1],0),eye(3));
            % 120 degrees about [1 1 1] cycles the axes: x -> y
            R = dcrg.geom.Rodrigues([1;1;1],2*pi/3);
            testCase.verifyEqual(R*[1;0;0],[0;1;0],AbsTol=1e-12);
        end
        function RodriguesPages(testCase)
            v = cat(3,[0;0;1],[1;0;0]);
            angle = reshape([pi/2,pi/3],1,1,[]);
            R = dcrg.geom.Rodrigues(v,angle);
            testCase.verifyEqual(R(:,:,1),dcrg.rotz(pi/2),AbsTol=1e-12);
            testCase.verifyEqual(R(:,:,2),dcrg.rotx(pi/3),AbsTol=1e-12);
        end
        function WedgeIsCrossProduct(testCase)
            a = [1;-2;3]; b = [0.5;4;-1];
            testCase.verifyEqual(dcrg.geom.Wedge(a)*b,cross(a,b),AbsTol=1e-12);
        end
        function NormaliseVectors(testCase)
            [out,scale] = dcrg.geom.norm([3;4;0]);
            testCase.verifyEqual(out,[0.6;0.8;0],AbsTol=1e-12);
            testCase.verifyEqual(scale,5,AbsTol=1e-12);
        end
        function MirrorAboutPlane(testCase)
            M = dcrg.geom.mirror([0;0;1]);
            testCase.verifyEqual(M*[1;2;3],[1;2;-3],AbsTol=1e-12);
            testCase.verifyEqual(M*M,eye(3),AbsTol=1e-12); % mirroring twice does nothing
        end
        function RotateVectorAboutVector(testCase)
            % angle in degrees
            testCase.verifyEqual(dcrg.geom.rotateAbout([1;0;0],[0;0;1],90),[0;1;0],AbsTol=1e-12);
            testCase.verifyEqual(dcrg.geom.rotateAbout([0;0;2],[0;0;1],45),[0;0;2],AbsTol=1e-12);
        end
        function PlaneLineIntersection(testCase)
            % the plane z = 1 and a segment from the origin to (2,2,2)
            [I,check] = dcrg.geom.plane_line_intersect([0 0 1],[0 0 1],[0 0 0],[2 2 2]);
            testCase.verifyEqual(I,[1 1 1],AbsTol=1e-12);
            testCase.verifyEqual(check,dcrg.geom.IntersectType.InsideSegment);
            % ... the same plane, but the segment stops before reaching it
            [~,check] = dcrg.geom.plane_line_intersect([0 0 1],[0 0 1],[0 0 0],[0.5 0.5 0.5]);
            testCase.verifyEqual(check,dcrg.geom.IntersectType.OutsideSegment);
            % ... a segment parallel to the plane
            [~,check] = dcrg.geom.plane_line_intersect([0 0 1],[0 0 1],[0 0 0],[1 0 0]);
            testCase.verifyEqual(check,dcrg.geom.IntersectType.NoIntersection);
        end
        %% small helpers
        function TernaryOperator(testCase)
            testCase.verifyEqual(dcrg.tern(true,'yes','no'),'yes');
            testCase.verifyEqual(dcrg.tern(1 > 2,5,6),6);
        end
        function NanUniqueKeepsOneNan(testCase)
            testCase.verifyEqual(dcrg.nanunique([3 1 NaN 1 NaN 2]),[1 2 3 NaN]);
            testCase.verifyEqual(dcrg.nanunique([2 2 1]),[1 2]);
        end
        function LinearlyIndependentColumns(testCase)
            % the second column is twice the first
            X = [1 2 0; 1 2 1];
            [Xsub,idx] = dcrg.la.licols(X);
            testCase.verifyEqual(numel(idx),2);
            testCase.verifyEqual(Xsub,X(:,idx));
            testCase.verifyEqual(rank(Xsub),rank(X));
        end
        function ConcatStructuresWithDifferentFields(testCase)
            S = dcrg.struct.concat(struct('a',1),struct('b',2),struct('a',3));
            testCase.verifySize(S,[1 3]);
            testCase.verifyEqual(S(3).a,3);
            testCase.verifyEqual(S(2).b,2);
            testCase.verifyEmpty(S(1).b); % fields a structure did not have are left blank
            testCase.verifyEmpty(S(2).a);
        end
        function MergeStructures(testCase)
            s = dcrg.struct.merge(struct('a',1,'b',2),struct('b',5,'c',7));
            testCase.verifyEqual(s,struct('a',1,'b',5,'c',7));
        end
        %% signals and aerodynamics
        function PowerSpectrumPeak(testCase)
            % a 5 Hz sine of amplitude 2, sampled for a whole number of cycles
            Fs = 64; t = (0:127)'/Fs;
            [f,P] = dcrg.sig.psd(2*sin(2*pi*5*t),Fs);
            [peak,i] = max(P);
            testCase.verifyEqual(f(i),5,AbsTol=1e-12);
            testCase.verifyEqual(peak,2,AbsTol=1e-12);
        end
        function StandardAtmosphereAtSeaLevel(testCase)
            [rho,a,T,P] = dcrg.aero.atmos(0);
            testCase.verifyEqual(rho,1.225,RelTol=1e-3);
            testCase.verifyEqual(a,340.294,RelTol=1e-4);
            testCase.verifyEqual(T,288.15,RelTol=1e-6);
            testCase.verifyEqual(P,101325,RelTol=1e-4);
        end
        function StandardAtmosphereAt11km(testCase)
            % the tropopause: 216.65 K and 22632 Pa
            [~,~,T,P] = dcrg.aero.atmos(11000);
            testCase.verifyEqual(T,216.65,RelTol=1e-4);
            testCase.verifyEqual(P,22632,RelTol=1e-3);
        end
    end
end
