using UnityEngine;
using System;

public sealed class MillionaireProgress : MonoBehaviour
{
    public static MillionaireProgress Instance { get; private set; }
    public const long MillionaireGoal = 1_000_000;
    public long Cash { get; private set; }
    public event Action<long, long> MoneyChanged;

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        Cash = Math.Max(0, PlayerPrefs.GetInt("career_cash", 25000));
    }

    public bool TrySpend(long amount)
    {
        if (amount < 0 || Cash < amount) return false;
        Cash -= amount;
        Save();
        return true;
    }

    public void Earn(long amount)
    {
        if (amount <= 0) return;
        Cash = Math.Min(long.MaxValue - amount, Cash) + amount;
        Save();
    }

    public float GoalProgress => Mathf.Clamp01(Cash / (float)MillionaireGoal);
    public bool IsMillionaire => Cash >= MillionaireGoal;

    private void Save()
    {
        PlayerPrefs.SetInt("career_cash", (int)Math.Min(int.MaxValue, Cash));
        PlayerPrefs.Save();
        MoneyChanged?.Invoke(Cash, MillionaireGoal);
    }
}
