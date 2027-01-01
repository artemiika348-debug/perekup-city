using UnityEngine;

public sealed class GameSession : MonoBehaviour
{
    public static GameSession Instance { get; private set; }

    [SerializeField] private ThirdPersonController playerController;
    [SerializeField] private ThirdPersonCamera followCamera;
    [SerializeField] private Transform player;
    [SerializeField] private Transform vehicleCameraTarget;

    private RideableVehicle activeVehicle;

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
    }

    public void BindRuntimePlayer(Transform runtimePlayer)
    {
        player = runtimePlayer;
        playerController = runtimePlayer != null ? runtimePlayer.GetComponent<ThirdPersonController>() : null;
        followCamera = Camera.main != null ? Camera.main.GetComponent<ThirdPersonCamera>() : null;
        if (followCamera != null) followCamera.SetTarget(runtimePlayer);
    }

    public void SetActiveVehicle(RideableVehicle vehicle)
    {
        if (vehicle == null || activeVehicle != null) return;
        activeVehicle = vehicle;
        if (playerController != null) playerController.enabled = false;
        if (player != null) player.gameObject.SetActive(false);
        if (followCamera != null) followCamera.SetTarget(vehicleCameraTarget != null
            ? vehicleCameraTarget : vehicle.transform);
    }

    public void ClearActiveVehicle(RideableVehicle vehicle)
    {
        if (activeVehicle != vehicle) return;
        activeVehicle = null;
        if (player != null)
        {
            player.position = vehicle.transform.position + vehicle.transform.right * 1.8f + Vector3.up * 0.3f;
            player.gameObject.SetActive(true);
        }
        if (playerController != null) playerController.enabled = true;
        if (followCamera != null && player != null) followCamera.SetTarget(player);
    }

    private void Update()
    {
        if (activeVehicle == null) return;

        float move = Input.GetAxisRaw("Vertical");
        float turn = Input.GetAxisRaw("Horizontal");
        activeVehicle.SetDriveInput(move, turn, Input.GetKey(KeyCode.Space));

        if (Input.GetKeyDown(KeyCode.E)) activeVehicle.Dismount();
        if (Input.GetKeyDown(KeyCode.R)) activeVehicle.TrySandBounce();
    }
}
