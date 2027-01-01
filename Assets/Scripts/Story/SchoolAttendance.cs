using System;
using TMPro;
using UnityEngine;

namespace PerekupCity.Story
{
    /// <summary>
    /// Ninth-grade attendance. The player may skip school, but parents react with anger,
    /// grounding and loss of allowance rather than graphic physical violence.
    /// </summary>
    public sealed class SchoolAttendance : MonoBehaviour
    {
        private const string AttendanceKey = "PerekupCity.School.LastAttendedDay";
        private const string SkippedKey = "PerekupCity.School.LastSkippedDay";
        [SerializeField] private TMP_Text statusText;
        [SerializeField] private int currentDay = 1;
        [SerializeField] private bool schoolDay = true;
        [SerializeField, Min(0)] private int groundingDaysAfterSkipping = 1;
        [SerializeField, Min(0)] private int allowancePenalty = 500;

        public bool AttendedToday { get; private set; }
        public bool SkippedToday { get; private set; }
        public bool ParentsAreAngry { get; private set; }
        public int GroundedUntilDay { get; private set; }
        public int LastAllowancePenalty { get; private set; }
        public bool IsGrounded => currentDay <= GroundedUntilDay;
        public bool CanDoAfterSchoolActivities => !schoolDay || AttendedToday || SkippedToday;
        public event Action AttendanceChanged;
        public event Action<string> ParentConsequenceTriggered;

        private void Start()
        {
            AttendedToday = PlayerPrefs.GetInt(AttendanceKey, -1) == currentDay;
            SkippedToday = PlayerPrefs.GetInt(SkippedKey, -1) == currentDay;
            RefreshStatus();
        }

        public bool AttendSchool()
        {
            if (!schoolDay || AttendedToday || SkippedToday) return false;
            AttendedToday = true;
            PlayerPrefs.SetInt(AttendanceKey, currentDay);
            PlayerPrefs.Save();
            RefreshStatus();
            AttendanceChanged?.Invoke();
            return true;
        }

        public bool SkipSchool()
        {
            if (!schoolDay || AttendedToday || SkippedToday) return false;
            SkippedToday = true;
            ParentsAreAngry = true;
            GroundedUntilDay = Mathf.Max(GroundedUntilDay, currentDay + groundingDaysAfterSkipping);
            LastAllowancePenalty = allowancePenalty;
            PlayerPrefs.SetInt(SkippedKey, currentDay);
            PlayerPrefs.Save();
            const string message = "Ты прогулял школу. Родители очень разозлились: дома будет серьёзный разговор, тебя могут оставить без прогулок и карманных денег.";
            ParentConsequenceTriggered?.Invoke(message);
            RefreshStatus();
            AttendanceChanged?.Invoke();
            return true;
        }

        public void BeginNewDay(int dayNumber, bool isSchoolDay)
        {
            currentDay = Mathf.Max(1, dayNumber);
            schoolDay = isSchoolDay;
            AttendedToday = PlayerPrefs.GetInt(AttendanceKey, -1) == currentDay;
            SkippedToday = PlayerPrefs.GetInt(SkippedKey, -1) == currentDay;
            if (!IsGrounded) ParentsAreAngry = false;
            RefreshStatus();
            AttendanceChanged?.Invoke();
        }

        private void RefreshStatus()
        {
            if (statusText == null) return;
            if (!schoolDay) statusText.text = "Сегодня выходной — школа не нужна.";
            else if (AttendedToday) statusText.text = "Уроки посещены. Теперь можно заниматься своими делами.";
            else if (SkippedToday) statusText.text = "Ты прогулял школу. Родители злятся: дома ждёт разговор.";
            else statusText.text = "Сегодня учебный день. Можешь пойти в школу или прогулять её на свой риск.";
            if (IsGrounded) statusText.text += " Ты под домашним наказанием до конца указанного срока.";
        }
    }
}