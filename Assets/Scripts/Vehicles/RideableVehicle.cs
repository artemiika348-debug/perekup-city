using UnityEngine;

public enum RideableKind { Car, Scooter, PitBike, Bicycle }

[RequireComponent(typeof(Rigidbody))]
public sealed class RideableVehicle : MonoBehaviour, IInteractable
{
    [Header("Vehicle")]
    [SerializeField] private RideableKind kind = RideableKind.Car;
    [SerializeField] private float motorTorque = 1500f;
    [SerializeField] private float maxSpeedKph = 120f;
    [SerializeField] private float steeringAngle = 28f;
    [SerializeField] private float brakeTorque = 2500f;
    [SerializeField] private WheelCollider[] driveWheels = System.Array.Empty<WheelCollider>();
    [SerializeField] private WheelCollider[] steerWheels = System.Array.Empty<WheelCollider>();
    [SerializeField] private WheelCollider[] allWheels = System.Array.Empty<WheelCollider>();
    [SerializeField] private Transform[] wheelMeshes = System.Array.Empty<Transform>();
    [SerializeField] private Animator vehicleAnimator;
    [SerializeField] private bool hasSandBounceMode;

    [Header("Recovery bounce")]
    [SerializeField] private float bounceImpulse = 5.5f;
    [SerializeField] private float bounceCooldown = 3f;

    private Rigidbody body;
    private bool isOccupied;
    private float nextBounceTime;
    private float throttle;
    private float steering;
    private float brake;

    public string InteractionPrompt => isOccupied ? "Выйти из транспорта" : "Сесть в транспорт";
    public RideableKind Kind => kind;
    public bool IsOccupied => isOccupied;
    public float SpeedKph => body != null ? body.velocity.magnitude * 3.6f : 0f;

    private void Awake()
    {
        body = GetComponent<Rigidbody>();
        body.interpolation = RigidbodyInterpolation.Interpolate;
        body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        body.centerOfMass += Vector3.down * 0.35f;
    }

    public void Interact()
    {
        if (isOccupied) Dismount();
        else Mount();
    }

    public void Mount()
    {
        if (isOccupied) return;
        isOccupied = true;
        GameSession.Instance?.SetActiveVehicle(this);
    }

    public void Dismount()
    {
        if (!isOccupied) return;
        isOccupied = false;
        throttle = steering = brake = 0f;
        GameSession.Instance?.ClearActiveVehicle(this);
    }

    public void SetDriveInput(float move, float turn, bool braking)
    {
        if (!isOccupied) return;
        throttle = Mathf.Clamp(move, -1f, 1f);
        steering = Mathf.Clamp(turn, -1f, 1f);
        brake = braking ? 1f : 0f;
    }

    private void FixedUpdate()
    {
        if (!isOccupied) return;
        float speedFactor = Mathf.Clamp01(1f - SpeedKph / Mathf.Max(1f, maxSpeedKph));
        float torque = motorTorque * speedFactor * throttle;
        if (kind == RideableKind.Bicycle) torque *= 0.45f;

        if (driveWheels != null)
            foreach (WheelCollider wheel in driveWheels)
                if (wheel != null) wheel.motorTorque = torque;
        if (steerWheels != null)
            foreach (WheelCollider wheel in steerWheels)
                if (wheel != null) wheel.steerAngle = steering * steeringAngle;
        if (allWheels != null)
            foreach (WheelCollider wheel in allWheels)
                if (wheel != null) wheel.brakeTorque = brake * brakeTorque;

        UpdateWheelVisuals();
        if (vehicleAnimator != null)
        {
            vehicleAnimator.SetFloat("Speed", SpeedKph);
            vehicleAnimator.SetFloat("Steering", steering);
        }
    }

    private void UpdateWheelVisuals()
    {
        if (allWheels == null || wheelMeshes == null) return;
        int count = Mathf.Min(allWheels.Length, wheelMeshes.Length);
        for (int i = 0; i < count; i++)
        {
            if (allWheels[i] == null || wheelMeshes[i] == null) continue;
            allWheels[i].GetWorldPose(out Vector3 position, out Quaternion rotation);
            wheelMeshes[i].SetPositionAndRotation(position, rotation);
        }
    }

    public bool TrySandBounce()
    {
        if (!isOccupied || !hasSandBounceMode || Time.time < nextBounceTime) return false;
        nextBounceTime = Time.time + bounceCooldown;
        body.AddForce(Vector3.up * bounceImpulse, ForceMode.Impulse);
        body.AddTorque(transform.right * Random.Range(-1.5f, 1.5f), ForceMode.Impulse);
        if (vehicleAnimator != null) vehicleAnimator.SetTrigger("SandBounce");
        return true;
    }

    public void SetOccupied(bool value) => isOccupied = value;
}
