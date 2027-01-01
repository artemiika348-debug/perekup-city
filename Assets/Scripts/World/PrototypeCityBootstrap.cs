using UnityEngine;
using UnityEngine.UI;
using TMPro;
using PerekupCity.Story;

/// <summary>Creates a playable greybox city when the first scene is opened.</summary>
public sealed class PrototypeCityBootstrap : MonoBehaviour
{
    [SerializeField] private bool createIntro = true;

    private void Start()
    {
        if (Camera.main == null) CreateCamera();
        CreateLighting();
        CreateGroundAndRoads();
        CreateBuildings();
        Transform player = CreatePlayer();
        Camera.main.GetComponent<ThirdPersonCamera>().SetTarget(player);
        CreateHud(player);
        CreateStorySystems();
    }

    private void CreateCamera()
    {
        var cameraObject = new GameObject("Main Camera");
        cameraObject.tag = "MainCamera";
        var camera = cameraObject.AddComponent<Camera>();
        camera.fieldOfView = 65f;
        cameraObject.AddComponent<AudioListener>();
        cameraObject.AddComponent<ThirdPersonCamera>();
    }

    private void CreateLighting()
    {
        var lightObject = new GameObject("Sun");
        var light = lightObject.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.15f;
        lightObject.transform.rotation = Quaternion.Euler(48f, -32f, 0f);
        RenderSettings.ambientLight = new Color(.55f, .58f, .62f);
    }

    private void CreateGroundAndRoads()
    {
        CreateCube("City ground", new Vector3(0, -.55f, 0), new Vector3(180, 1, 180), new Color(.25f,.42f,.25f), true);
        CreateCube("Main road", new Vector3(0, .02f, 0), new Vector3(12, .12f, 180), new Color(.13f,.14f,.16f), true);
        CreateCube("Cross road", new Vector3(0, .03f, 0), new Vector3(180, .12f, 10), new Color(.13f,.14f,.16f), true);
        for (int i=-8;i<=8;i++)
        {
            CreateCube("Road marking", new Vector3(0,.1f,i*10), new Vector3(.22f,.03f,4), Color.white, false);
            CreateCube("Road marking", new Vector3(i*10,.1f,0), new Vector3(4,.03f,.22f), Color.white, false);
        }
    }

    private void CreateBuildings()
    {
        var random = new System.Random(348);
        for (int x=-4;x<=4;x++)
        for (int z=-4;z<=4;z++)
        {
            if (Mathf.Abs(x)<2 || Mathf.Abs(z)<2) continue;
            float h = 5f + (float)random.NextDouble()*19f;
            float w = 5f + (float)random.NextDouble()*5f;
            float d = 5f + (float)random.NextDouble()*5f;
            var color = new Color(.35f+(float)random.NextDouble()*.35f,.36f+(float)random.NextDouble()*.3f,.4f+(float)random.NextDouble()*.3f);
            CreateCube("Building", new Vector3(x*17f,h*.5f,z*17f), new Vector3(w,h,d), color, true);
        }
        CreateCube("School building", new Vector3(25,4,25), new Vector3(18,8,14), new Color(.78f,.72f,.55f), true);
        CreateCube("School sign", new Vector3(25,8.5f,17.8f), new Vector3(10,1.3f,.25f), new Color(.1f,.2f,.45f), false);
    }

    private Transform CreatePlayer()
    {
        var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Player - ninth grade";
        player.transform.position = new Vector3(3,1,3);
        player.GetComponent<Renderer>().material.color = new Color(.18f,.32f,.72f);
        var collider = player.GetComponent<CapsuleCollider>();
        Destroy(collider);
        player.AddComponent<CharacterController>();
        player.AddComponent<ThirdPersonController>();
        var session = new GameObject("Game Session").AddComponent<GameSession>();
        session.SendMessage("BindRuntimePlayer", player.transform, SendMessageOptions.DontRequireReceiver);
        return player.transform;
    }

    private void CreateHud(Transform player)
    {
        var canvasObject = new GameObject("Mobile HUD", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
        var canvas = canvasObject.GetComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;
        var scaler = canvasObject.GetComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = new Vector2(1920,1080);
        AddHudText(canvas.transform, "ПЕРЕКУП: БОЛЬШОЙ ГОРОД", new Vector2(0,1), new Vector2(20,-25), 30, TextAnchor.UpperLeft);
        AddHudText(canvas.transform, "WASD / левый стик — движение   •   Shift — бег", new Vector2(0,0), new Vector2(20,25), 22, TextAnchor.LowerLeft);
        var eventSystem = new GameObject("EventSystem");
        eventSystem.AddComponent<UnityEngine.EventSystems.EventSystem>();
        eventSystem.AddComponent<UnityEngine.EventSystems.StandaloneInputModule>();
    }

    private void AddHudText(Transform parent,string value,Vector2 anchor,Vector2 position,int size,TextAnchor alignment)
    {
        var obj = new GameObject(value,typeof(RectTransform),typeof(Text));
        obj.transform.SetParent(parent,false);
        var rect=obj.GetComponent<RectTransform>();
        rect.anchorMin=rect.anchorMax=anchor; rect.anchoredPosition=position; rect.sizeDelta=new Vector2(1100,60);
        var text=obj.GetComponent<Text>(); text.text=value; text.font=Resources.GetBuiltinResource<Font>("Arial.ttf");
        text.fontSize=size; text.color=Color.white; text.alignment=alignment;
    }

    private void CreateStorySystems()
    {
        var school = new GameObject("School Attendance").AddComponent<SchoolAttendance>();
        school.BeginNewDay(1,true);
        if (!createIntro) return;
        var intro = new GameObject("Life Intro").AddComponent<IntroSequence>();
        var root = new GameObject("Intro Overlay",typeof(RectTransform),typeof(Image));
        root.transform.SetParent(GameObject.Find("Mobile HUD").transform,false);
        var rect=root.GetComponent<RectTransform>(); rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.offsetMin=Vector2.zero;rect.offsetMax=Vector2.zero;
        root.GetComponent<Image>().color=new Color(.02f,.03f,.07f,.96f);
        var title=CreateOverlayText(root.transform,"ТВОЯ ЖИЗНЬ",new Vector2(0,0.68f),new Vector2(0,0),new Vector2(1500,100),42);
        var narration=CreateOverlayText(root.transform,"",new Vector2(0,0.48f),new Vector2(0,0),new Vector2(1500,220),28);
        var next=CreateButton(root.transform,"ДАЛЕЕ",new Vector2(0.62f,0.16f));
        var skip=CreateButton(root.transform,"ПРОПУСТИТЬ",new Vector2(0.38f,0.16f));
        intro.Configure(root,title,narration,next,skip);
    }

    private TMP_Text CreateOverlayText(Transform parent,string value,Vector2 anchor,Vector2 offset,Vector2 size,int fontSize)
    {
        var obj=new GameObject("Text",typeof(RectTransform),typeof(TextMeshProUGUI));
        obj.transform.SetParent(parent,false);
        var rect=obj.GetComponent<RectTransform>();rect.anchorMin=rect.anchorMax=anchor;rect.anchoredPosition=offset;rect.sizeDelta=size;
        var text=obj.GetComponent<TextMeshProUGUI>();text.text=value;text.fontSize=fontSize;text.alignment=TextAlignmentOptions.Center;text.color=Color.white;
        return text;
    }

    private Button CreateButton(Transform parent,string label,Vector2 anchor)
    {
        var obj=new GameObject(label,typeof(RectTransform),typeof(Image),typeof(Button));
        obj.transform.SetParent(parent,false);
        var rect=obj.GetComponent<RectTransform>();rect.anchorMin=rect.anchorMax=anchor;rect.anchoredPosition=Vector2.zero;rect.sizeDelta=new Vector2(300,85);
        obj.GetComponent<Image>().color=new Color(.12f,.35f,.68f);
        var text=CreateOverlayText(obj.transform,label,new Vector2(.5f,.5f),Vector2.zero,new Vector2(280,70),24);
        return obj.GetComponent<Button>();
    }

    private GameObject CreateCube(string name,Vector3 position,Vector3 scale,Color color,bool collider)
    {
        var obj=GameObject.CreatePrimitive(PrimitiveType.Cube);obj.name=name;obj.transform.position=position;obj.transform.localScale=scale;
        obj.GetComponent<Renderer>().material.color=color;
        if(!collider) Destroy(obj.GetComponent<Collider>());
        return obj;
    }
}
