/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 5. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================

[과제 개요 및 실무 시나리오]
개별 거래를 유지하면서 부서 평균과 전체 판매금액 및 거래 비중을 분석합니다.

[과제 목표]
윈도우 함수, CASE WHEN 및 비즈니스 지표 해석

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 테이블: sales, products, product_groups, customers, sales_departments

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
Part 4를 먼저 완료하고 base_sales View가 존재하는지 확인하세요.
===============================================================================
*/
select * from base_sales

/* ============================================================================
문제 5-1. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================
[필수 요구사항]
1. Part 4에서 생성한 base_sales View를 사용하세요.
2. AVG(), SUM() 윈도우 함수로 다음 값을 계산하세요.
   dept_avg_sales: 부서 평균 거래 판매금액
   dept_total_sales: 부서 전체 판매금액
   sales_diff = sale_amount - dept_avg_sales
   sales_ratio = (sale_amount / dept_total_sales) * 100
3. CASE WHEN으로 sales_level을 생성하세요.
   평균 초과: 개별 금액 > 부서 평균
   평균 동일: 개별 금액 = 부서 평균
   평균 미만: 개별 금액 < 부서 평균
4. 다음 10개 컬럼을 출력하세요.
   sale_id, sale_date, sales_dept_name, product_name, sale_amount,
   dept_avg_sales, dept_total_sales, sales_diff, sales_ratio, sales_level
5. 평균, 차이, 비중은 소수점 둘째 자리까지 표시하세요.
   평균 초과 여부는 반올림 전 값으로 판단하세요.
6. sales_dept_id 오름차순, sale_amount 내림차순, sale_id 오름차순으로 정렬하세요.
7. 결과 행 수가 base_sales 행 수와 동일한지 확인하세요.

[유의사항]
정수 나눗셈 및 분모가 0인 경우를 고려하세요.
===============================================================================
*/

-- 5-1. 개별 거래의 영업부서 평균 대비 판매 실적 분석 SQL 작성
select 
	sale_id,
	sale_date,
	sales_dept_name,
	product_name,
	sale_amount,
	round(avg(sale_amount) over(partition by sales_dept_name),2) as dept_avg_sales,
	sum(sale_amount) over(partition by sales_dept_name) as dept_total_sales,
	round(sale_amount - avg(sale_amount) over(partition by sales_dept_name),2) as sales_diff,
	round((sale_amount*100.0 / sum(sale_amount) over(partition by sales_dept_name)),2) as sales_ratio,
	case
    	when sale_amount > avg(sale_amount) over(partition by sales_dept_name) then '평균 초과'
    	when sale_amount = avg(sale_amount) over(partition by sales_dept_name) then '평균 동일'
		when sale_amount < avg(sale_amount) over(partition by sales_dept_name) then '평균 미만'
	end as sales_level
from base_sales
order by dept_avg_sales desc,sales_dept_id asc, sale_amount desc, sale_id asc


-- 분석 결과와 base_sales의 행 수 비교 SQL 작성

--분석 결과 행 수
with indivisual_dept as(
select 
	sale_id,
	sale_date,
	sales_dept_name,
	product_name,
	sale_amount,
	round(avg(sale_amount) over(partition by sales_dept_name),2) as dept_avg_sales,
	sum(sale_amount) over(partition by sales_dept_name) as dept_total_sales,
	round(sale_amount - avg(sale_amount) over(partition by sales_dept_name),2) as sales_diff,
	round((sale_amount*100.0 / sum(sale_amount) over(partition by sales_dept_name)),2) as sales_ratio,
	case
    	when sale_amount > avg(sale_amount) over(partition by sales_dept_name) then '평균 초과'
    	when sale_amount = avg(sale_amount) over(partition by sales_dept_name) then '평균 동일'
		when sale_amount < avg(sale_amount) over(partition by sales_dept_name) then '평균 미만'
	end as sales_level
from base_sales
)
select count(*) from indivisual_dept

--base_sales 행 수
select count(*) from base_sales

-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)

--부서별 총 판매 금액순으로 정렬
select 
	sale_id,
	sale_date,
	sales_dept_name,
	product_name,
	sale_amount,
	round(avg(sale_amount) over(partition by sales_dept_name),2) as dept_avg_sales,
	sum(sale_amount) over(partition by sales_dept_name) as dept_total_sales,
	round(sale_amount - avg(sale_amount) over(partition by sales_dept_name),2) as sales_diff,
	round((sale_amount*100.0 / sum(sale_amount) over(partition by sales_dept_name)),2) as sales_ratio,
	case
    	when sale_amount > avg(sale_amount) over(partition by sales_dept_name) then '평균 초과'
    	when sale_amount = avg(sale_amount) over(partition by sales_dept_name) then '평균 동일'
		when sale_amount < avg(sale_amount) over(partition by sales_dept_name) then '평균 미만'
	end as sales_level
from base_sales
order by dept_total_sales desc,sales_dept_id asc, sale_amount desc, sale_id asc

--부서별 거래 건수 계산
select sales_dept_name,count(*)
from base_sales
group by sales_dept_name

/* ============================================================================
[필수 설명 및 결과 해석]
1. 평균 거래 판매금액이 가장 높은 부서와 낮은 부서 및 각각의 평균을 제시하세요.
답변: 
가장 낮은 부서 : 강원영업팀 618447.81
가장 높은 부서 : 충청영업팀 1560650.13

2. 한 부서를 선택하여 판매 비중이 가장 높은 거래의 비중과 의미를 설명하세요.
답변: 
충청영업팀을 기준으로
판매 비중이 가장 높은 거래 : 인펙트주
비중 : 17.40
의미 : 충청 영엽팀이 판매한 전체 상품 중 인펙트주 상품의 비중이 가장 높았다.

3. 평균 거래 판매금액 1위 부서가 전체 판매금액도 1위인지 거래 건수와 관련지어 설명하세요.
답변: 
평균 거래 판매 금액 1위 : 충청영업팀 1560650.13 / 거래건수 15
부서 전체 판매 금액 1위 : 호남영업팀 34490967 / 거래건수 26
거래 건수를 기준으로, 한 건당의 평균 금액은 충청 영업팀이 더 높지만,
평균 금액에 전체 거래 건수를 곱하여 계산하는 전체 판매 금액에서 호남 영업팀이 더 높은 것으로 나타난다.

4. 평균 및 전체 판매금액만으로 업무 성과를 평가할 때의 한계를 설명하세요.
답변: 
평균은 한 건당 판매한 금액의 대략 값을 알지만 그 금액으로 얼만큼 팔았는지 알 수 없고
전체 판매금액은 같은 금액이더라도 판매총량만 알수 있을 뿐 세부적으로 물건 당 가격이나 물건 판매 개수를 알 수 없다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] AVG와 SUM을 윈도우 함수로 사용했다.
[ ] PARTITION BY 기준은 영업부서 ID이다.
[ ] 개별 거래 행을 유지하고 결과 행 수를 검증했다.
[ ] 판매 비중의 분모는 부서 전체 판매금액이다.
[ ] 차이, 분류, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 수치로 지표와 성과 평가의 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
