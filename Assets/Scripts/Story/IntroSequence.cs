using System;
using System.Collections;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace PerekupCity.Story
{
    /// <summary>Skippable opening sequence: school life, first earnings, first resale, growing up, big goal.</summary>
    public sealed class IntroSequence : MonoBehaviour
    {
        [Serializable]
        private struct Chapter
        {
            public string title;
            [TextArea(2, 5)] public string narration;
            [Min(0.5f)] public float duration;
        }

        [Header("UI")]
        [SerializeField] private GameObject root;
        [SerializeField] private TMP_Text titleText;
        [SerializeField] private TMP_Text narrationText;
        [SerializeField] private Button continueButton;
        [SerializeField] private Button skipButton;

        [Header("Story")]
        [SerializeField] private Chapter[] chapters =
        {
            new Chapter { title = "Обычный школьник", narration = "Тебе 15 лет. Каждый день — школа, домашние задания и мечты о большой жизни. Денег почти нет, но ты хочешь сам решать, каким будет твоё будущее.", duration = 6f },
            new Chapter { title = "Первые деньги", narration = "После уроков ты берёшься за небольшие поручения и подработки. Учишься копить, считать расходы и не тратить всё сразу.", duration = 6f },
            new Chapter { title = "Первый шанс", narration = "Однажды ты находишь вещь, которую можно выгодно перепродать. Это маленькая сделка, но именно так начинается твой путь перекупа.", duration = 6f },
            new Chapter { title = "Город возможностей", narration = "Проходят годы. Ты становишься самостоятельнее, знакомишься с людьми и выходишь на рынок подержанных вещей и транспорта. Большой город теперь открыт перед тобой.", duration = 7f },
            new Chapter { title = "Цель — 180 миллионов", narration = "Начни с малого, проверяй каждую сделку и строй своё дело. Твоя большая цель — состояние в 180 000 000 ₽. История начинается прямо сейчас.", duration = 7f }
        };

        public event Action Completed;
        private int currentChapter;
        private Coroutine sequence;

        private void Awake()
        {
            if (continueButton != null) continueButton.onClick.AddListener(ShowNext);
            if (skipButton != null) skipButton.onClick.AddListener(Finish);
        }

        private void OnDestroy()
        {
            if (continueButton != null) continueButton.onClick.RemoveListener(ShowNext);
            if (skipButton != null) skipButton.onClick.RemoveListener(Finish);
        }

        private void Start()
        {
            if (root != null) root.SetActive(true);
            if (chapters == null || chapters.Length == 0) { Finish(); return; }
            currentChapter = 0;
            DisplayChapter();
        }

        private void DisplayChapter()
        {
            if (currentChapter >= chapters.Length) { Finish(); return; }
            if (titleText != null) titleText.text = chapters[currentChapter].title;
            if (narrationText != null) narrationText.text = chapters[currentChapter].narration;
            if (sequence != null) StopCoroutine(sequence);
            sequence = StartCoroutine(AutoAdvance(chapters[currentChapter].duration));
        }

        private IEnumerator AutoAdvance(float delay)
        {
            yield return new WaitForSeconds(delay);
            ShowNext();
        }

        public void ShowNext()
        {
            if (currentChapter >= chapters.Length) return;
            currentChapter++;
            DisplayChapter();
        }

        public void Finish()
        {
            if (sequence != null) StopCoroutine(sequence);
            sequence = null;
            if (root != null) root.SetActive(false);
            Completed?.Invoke();
            enabled = false;
        }
    }
}