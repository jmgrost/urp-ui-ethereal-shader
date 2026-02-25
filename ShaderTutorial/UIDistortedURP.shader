Shader "Custom/UIDistortedURP"
{
    Properties
    {
        // Main sprite texture (the artwork created by the artists)
        _MainTex ("Sprite Texture", 2D) = "white" {}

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

            // =========================
            // FRAGMENT SHADER FUNCTION
            // =========================
            half4 frag(v2f i) : SV_Target
            {

                // Sample texture normally. SAMPLE_TEXTURE2D URP macro to read the texture correctly depending on the platform
                half4 tex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv);

                // Apply UI tint
                return half4(tex.rgb * i.color.rgb,
                             tex.a   * i.color.a);
            }

            ENDHLSL
        }
    }

    FallBack "Sprites/Default"
}