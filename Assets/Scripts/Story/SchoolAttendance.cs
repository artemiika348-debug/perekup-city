using System;
using TMPro;
using UnityEngine;

namespace PerekupCity.Story
{
    /// <summary>
    /// Basic school attendance state for the ninth-grade start. Connect the school entrance
    /// interaction to AttendSchool() and gate after-school activities with CanDoAfterSchoolActivities.
    /// The caller should advance the in-game day and call BeginNewDay() for each new school day.
    /// </summary>
    public sealed class SchoolAttendance : MonoBehaviour
    {
        private const string AttendanceKey = "PerekupCity.School.LastAttendedDay";
        [SerializeField] private TMP_Text statusText;
        [SerializeField] private int currentDay = 1;
        [SerializeField] private bool schoolDay = true;

        public bool AttendedToday { get; private set; }
        public bool CanDoAfterSchoolActivities => !schoolDay || AttendedToday;
        public event Action AttendanceChanged;

        private void Start()
        {
            AttendedToday = PlayerPrefs.GetInt(AttendanceKey, -1) == currentDay;
            RefreshStatus();
        }

        public bool AttendSchool()
        {
            if (!schoolDay || AttendedToday) return false;
            AttendedToday = true;
            PlayerPrefs.SetInt(AttendanceKey, currentDay);
            PlayerPrefs.Save();
            RefreshStatus();
            AttendanceChanged?.Invoke();
            return true;
        }

        public void BeginNewDay(int dayNumber, bool isSchoolDay)
        {
            currentDay = Mathf.Max(1, dayNumber);
            schoolDay = isSchoolDay;
            AttendedToday = PlayerPrefs.GetInt(AttendanceKey, -1) == currentDay;
            RefreshStatus();
            AttendanceChanged?.Invoke();
        }

        private void RefreshStatus()
        {
            if (statusText == null) return;
            if (!schoolDay) statusText.text = "Сегодня выходной — школа не нужна.";
            else if (AttendedToday) statusText.text = "Уроки посещены. Теперь можно заниматься своими делами.";
            else statusText.text = "Сегодня учебный день. Сначала сходи в школу!";
        }
    }
}