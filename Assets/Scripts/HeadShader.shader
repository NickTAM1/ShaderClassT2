Shader "Unlit/HeadShader"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        // Add a cube map property for the shader
        _CubeTex ("Cube Texture", CUBE) = "" {} 
        // Add a property to control the period of the sine and tangent waves
        _Period ("Period", Range(0.0, 8.0)) = 3.0 
        // Add a color property to tint the texture
        _Color ("Tint", Color) = (1,1,1,1)
        // Add properties to control the intensity of the glow and scan effects
        _GlowInt ("Glow Intensity", Range(0.0, 2.0)) = 0.4 
        // Add a property to control the intensity of the scan effect
        _ScanInt ("Scan Intensity", Range(0.0, 1.0)) = 0.2
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                UNITY_FOG_COORDS(1)
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            samplerCUBE _CubeTex;
            float4 _MainTex_ST;
            float _Period;
            float4 _Color;
            float _GlowInt;
            float _ScanInt;


            v2f vert (appdata v)
            {
               v2f o;
               float s, c;

               v.vertex.x += sin(_Time.y + v.vertex.y * 2.0); // add a horizontal sine wave based on the y position and time
               sincos(_Time.y + v.vertex.x * _Period, s, c); // calculate sine and cosine values based on the x position and time, using the _Period property to control the frequency of the wave
               v.vertex.z += c;
               v.vertex.y += tan(_Time.y + v.vertex.x * _Period); // add a vertical tangent wave based on the x position and time, using the _Period property to control the frequency of the wave
                
               o.vertex = UnityObjectToClipPos(v.vertex);
               o.uv = TRANSFORM_TEX(v.uv, _MainTex);
               UNITY_TRANSFER_FOG(o,o.vertex);
               return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // sample the texture
                fixed4 col = tex2D(_MainTex, i.uv);
                float3 cubeDir = normalize(float3(i.uv * 2.0 - 1.0, 1.0)); // convert uv to direction vector for cube map sampling
                fixed4 cubeCol = texCUBE(_CubeTex, cubeDir); // sample the cube map using the direction vector
                col = lerp(col, cubeCol, 0.5); // blend the 2D texture color with the cube map color

                col *= _Color;

                float pulse = (sin(_Time.y * 2.0) * 0.5 + 0.5) * _GlowInt;
                col.rgb += pulse;

                float scan = sin(i.uv.y * 120.0 + _Time.y * 6.0) * 0.5 + 0.5;
                col.rgb += scan * _ScanInt;
                              
                // apply fog    
                UNITY_APPLY_FOG(i.fogCoord, col);
                return col;
            }
            ENDCG
        }
    }
}
