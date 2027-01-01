using UnityEngine;
using System;
using System.Globalization;

public sealed class MillionaireProgress : MonoBehaviour
{
    public static MillionaireProgress Instance { get; private set; }
    public const long MillionaireGoal = 180_000_000L;
    public long Cash { get; private set; }
    public event Action<long, long> MoneyChanged;

    private const string CashKey = "career_cash_v2";

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;

        // Store as text so balances above Int32.MaxValue remain safe.
        string saved = PlayerPrefs.GetString(CashKey, "25000");
        Cash = long.TryParse(saved, NumberStyles.Integer, CultureInfo.InvariantCulture, out long value)
            ? Math.Max(0L, value)
            : 25000L;
        MoneyChanged?.Invoke(Cash, MillionaireGoal);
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
        Cash = Cash > long.MaxValue - amount ? long.MaxValue : Cash + amount;
        Save();
    }

    public float GoalProgress => Mathf.Clamp01(Cash / (float)MillionaireGoal);
    public bool IsMillionaire => Cash >= MillionaireGoal;

    private void Save()
    {
        PlayerPrefs.SetString(CashKey, Cash.ToString(CultureInfo.InvariantCulture));
        PlayerPrefs.Save();
        MoneyChanged?.Invoke(Cash, MillionaireGoal);
    }
}
