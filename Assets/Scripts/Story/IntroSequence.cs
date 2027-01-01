using System;
using System.Collections;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace PerekupCity.Story
{
    /// <summary>Opening life story from birth to the start of ninth grade.</summary>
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

        [Header("Life story")]
        [SerializeField] private Chapter[] chapters =
        {
            new Chapter { title = "Сначала — свет", narration = "Всё начинается в тишине. Вокруг ослепительно белый свет. Ты ещё ничего не знаешь об этом мире — ты только родился.", duration = 5f },
            new Chapter { title = "Мама и папа", narration = "Свет постепенно становится мягче. Ты впервые видишь маму и папу. Они улыбаются тебе и обещают быть рядом, пока ты растёшь.", duration = 6f },
            new Chapter { title = "Первые шаги", narration = "Проходит время. Ты учишься держать голову, говорить первые слова и делать первые неуверенные шаги. Родители радуются каждому твоему маленькому успеху.", duration = 6f },
            new Chapter { title = "Детский сад", narration = "Ты знакомишься с другими детьми, учишься играть вместе, делиться и находить друзей. Мир становится всё больше и интереснее.", duration = 6f },
            new Chapter { title = "Первый класс", narration = "Наступает важный день: ты впервые идёшь в школу. Новый рюкзак, класс, учитель и первые уроки. Теперь учёба становится частью твоей жизни.", duration = 6f },
            new Chapter { title = "Школьные годы", narration = "Годы идут. Ты учишься читать, писать, считать, находишь друзей и иногда получаешь плохие оценки. Бывают контрольные, домашние задания и каникулы.", duration = 7f },
            new Chapter { title = "Девятый класс", narration = "Тебе 15 лет. Ты уже в девятом классе. Впереди экзамены и важные решения о будущем. Ты всё ещё школьник, поэтому в учебные дни обязан ходить на уроки. Прогуливать школу просто так не получится.", duration = 8f },
            new Chapter { title = "Твоя история начинается", narration = "После школы у тебя остаётся свободное время. Можно помогать родителям, копить карманные деньги и постепенно учиться выгодно покупать и продавать вещи. Большая цель — однажды заработать 180 000 000 ₽. Но сначала — уроки!", duration = 8f }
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