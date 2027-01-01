using System;
using System.Collections;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace PerekupCity.Story
{
    public sealed class IntroSequence : MonoBehaviour
    {
        [Serializable] private struct Chapter { public string title; [TextArea(2,5)] public string narration; [Min(.5f)] public float duration; }
        [SerializeField] private GameObject root;
        [SerializeField] private TMP_Text titleText, narrationText;
        [SerializeField] private Button continueButton, skipButton;
        [SerializeField] private Chapter[] chapters = {
            new Chapter{title="Сначала — белый свет",narration="Вокруг ослепительно белый свет. Ты только что родился.",duration=5},
            new Chapter{title="Мама и папа",narration="Ты впервые видишь маму и папу. Они бережно держат тебя и улыбаются.",duration=6},
            new Chapter{title="Первые годы",narration="Ты растёшь, учишься говорить, делать первые шаги и узнаёшь мир.",duration=6},
            new Chapter{title="Детский сад",narration="Ты находишь друзей, играешь и готовишься к большой школе.",duration=6},
            new Chapter{title="Первый класс",narration="Первый звонок, новый рюкзак и первые уроки. Начинается школьная жизнь.",duration=6},
            new Chapter{title="Школьные годы",narration="Ты взрослеешь, учишься, сдаёшь контрольные и проводишь время с друзьями.",duration=7},
            new Chapter{title="Девятый класс",narration="Тебе 15 лет. Ты учишься в девятом классе. В учебные дни нужно решить: пойти на уроки или прогулять и столкнуться с последствиями.",duration=8},
            new Chapter{title="Твоя история начинается",narration="После уроков можно помогать родителям, копить деньги и делать первые выгодные сделки. Твоя большая цель — 180 000 000 ₽.",duration=8}
        };
        private int current; private Coroutine sequence;
        public event Action Completed;
        public void Configure(GameObject panel,TMP_Text title,TMP_Text narration,Button next,Button skip)
        {
            root=panel;titleText=title;narrationText=narration;continueButton=next;skipButton=skip;
            continueButton.onClick.AddListener(ShowNext);skipButton.onClick.AddListener(Finish);
        }
        private void Start(){if(root!=null)root.SetActive(true);current=0;Display();}
        private void Display(){
            if(current>=chapters.Length){Finish();return;}
            titleText.text=chapters[current].title;narrationText.text=chapters[current].narration;
            if(sequence!=null)StopCoroutine(sequence);sequence=StartCoroutine(Auto(chapters[current].duration));
        }
        private IEnumerator Auto(float seconds){yield return new WaitForSeconds(seconds);ShowNext();}
        public void ShowNext(){current++;Display();}
        public void Finish(){if(sequence!=null)StopCoroutine(sequence);sequence=null;if(root!=null)root.SetActive(false);Completed?.Invoke();enabled=false;}
    }
}