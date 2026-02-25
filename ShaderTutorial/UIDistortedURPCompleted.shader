Shader "Custom/UIDistortedURPCompleted"
{
    Properties
    {
        // Main sprite texture (the artwork created by the artists)
        _MainTex ("Sprite Texture", 2D) = "white" {}
        _DistortionStrength ("_DistortionStrength", Range(0, 0.2)) = 0.05
        _DistortionSpeed ("DistortionSpeed", Float) = 1
        _DistortionFrequency ("Distortion Frecuency", Float) = 10.0

        // Stencil properties required for UI Mask support
        [HideInInspector] _StencilComp ("Stencil Comparison", Float) = 8
        [HideInInspector] _Stencil ("Stencil ID", Float) = 0
        [HideInInspector] _StencilOp ("Stencil Operation", Float) = 0
        [HideInInspector] _StencilWriteMask ("Stencil Write Mask", Float) = 255
        [HideInInspector] _StencilReadMask ("Stencil Read Mask", Float) = 255
        [HideInInspector] _ColorMask ("Color Mask", Float) = 15
    }

    SubShader
    {
        Tags
        {
            // Transparent UI shader compatible with URP
            "RenderType"="Transparent"
            "Queue"="Transparent"
            "RenderPipeline"="UniversalPipeline"
            "IgnoreProjector"="True"
            "PreviewType"="Plane"
            "CanUseSpriteAtlas"="True"
        }

        Stencil
        {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off
        ColorMask [_ColorMask]

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // Include core URP shader utilities
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // =========================
            // INPUT DATA FROM MESH
            // =========================
            //It defines the data that comes from the mesh into the GPU pipeline.
            //
            struct appdata
            {
                float4 vertex : POSITION;   // Object space vertex position
                float2 uv     : TEXCOORD0;  // UV coordinates
                float4 color  : COLOR;      // Vertex color (UI tint)
            };

            // =========================
            // DATA SENT TO FRAGMENT
            // =========================
            //v2f is the data structure that passes information from the Vertex Shader to the Fragment Shader..
            //This means every pixel will receive:
            //* vertex → transformed position in clip space
            //* uv → texture coordinates
            //* color → vertex tint (UI color)
            struct v2f
            {
                float4 vertex : SV_POSITION; // Clip space position
                float2 uv     : TEXCOORD0;   // Interpolated UV
                float4 color  : COLOR;       // Interpolated tint color
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST; // Tiling & Offset
                float _DistortionStrength;
                float _DistortionSpeed;
                float _DistortionFrequency;
            CBUFFER_END


            // =========================
            // VERTEX SHADER FUNCTION
            // =========================
            v2f vert(appdata v)
            {
                v2f o;
                // Transform object space to clip space
                o.vertex = TransformObjectToHClip(v.vertex.xyz);
                // Apply texture tiling & offset
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                // Pass UI tint color
                o.color = v.color;
                return o;
            }

            // --------------------------------------------------
            // Random function (Book of Shaders style)
            // --------------------------------------------------
            float random(float2 p)
            {
                return frac(sin(dot(p, float2(12.9898,78.233))) * 43758.5453);
            }

            // --------------------------------------------------
            // 2D Value Noise
            // --------------------------------------------------
            float noise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);

                // Smooth interpolation curve (Hermite)
                f = f * f * (3.0 - 2.0 * f);

                float a = random(i);
                float b = random(i + float2(1.0, 0.0));
                float c = random(i + float2(0.0, 1.0));
                float d = random(i + float2(1.0, 1.0));

                return lerp(lerp(a, b, f.x),
                        lerp(c, d, f.x),
                        f.y);
            }

            // =========================
            // FRAGMENT SHADER FUNCTION
            // =========================
            half4 frag(v2f i) : SV_Target
            {

                float t = _Time.y * _DistortionSpeed;

                float2 p = i.uv * _DistortionFrequency + t;

                float2 wobble;
                wobble.x = noise(p);
                wobble.y = noise(p + float2(5.2, 1.3));

                float2 distortedUV = i.uv + wobble * _DistortionStrength;

                // Sample texture normally. SAMPLE_TEXTURE2D URP macro to read the texture correctly depending on the platform
                half4 tex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, distortedUV);

                // Apply UI tint
                return half4(tex.rgb * i.color.rgb,
                             tex.a   * i.color.a);
            }

            ENDHLSL
        }
    }

    FallBack "Sprites/Default"
}