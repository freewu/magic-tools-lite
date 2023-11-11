<template>
	<view>
		<view class="zb">
<!-- 	    <span class="zb-1" style="width: 15%">15%</span>
			<span class="zb-2" style="width: 30%">30%</span>
			<span class="zb-3" style="width: 30%">30%</span>
			<span class="zb-4" style="width: 25%">25%</span>
			-->
			<span :class='color'>{{ genResult(result.toFixed(1)) }}</span>
		</view>
	</view>
</template>

<script>
import { weightUnitList } from './data';
export default {
	name: 'bmi-result',
	props:[ 'result' ],
	data () {
		return {
			color : "zb-4"
			//result: 0
		}
	},
	created () {
		// console.log(this.weight);
		// console.log(this.length);
		//this.calcBMI();
	},
	
	watch: {
		result(newVal, oldVal) {
			// 监听文本框值的改变
			if (newVal !== oldVal) {
				this.color = this.genColor(newVal);
			}
		}
	},
	methods: {
		genColor: function(v) {
			/**
			 * ＜18.5 偏瘦 低(但其他疾病危险性增加)
				18.5-23.9 正常 平均水平
				24-27.9 超重 
				≥28 肥胖 
			 */
			if(v < 18.5) return "zb-1";
			if(v >= 18.5 && v < 23.9) return "zb-2";
			if(v >= 24 && v < 27.9) return "zb-3";
			if(v >= 28) return "zb-4";
			return "";
		},
		genResult: function(v) {
			if(v < 18.5) return v + "  偏瘦";
			if(v >= 18.5 && v < 23.9) return v + "  正常";
			if(v >= 24 && v < 27.9) return v + "  超重";
			if(v >= 28) return v + "  肥胖";
			return v;
		}
	}
}
</script>

<style lang="stylus" scoped>
.zb {
	display: flex;
	position: relative;
	width: 100%;
	span {
		display: flex;
		align-items: center;
		justify-content: center;
		width: 116px;
		height: 36px;
	}
	.zb-1 {
		flex: 1;
		background: linear-gradient(
			90deg,
			rgba(166, 168, 167, 0.2) 0%,
			rgba(166, 168, 167, 0.1) 90%
		);
	}
	.zb-2 {
		flex: 1;
		background: linear-gradient(
			90deg,
			rgba(102, 204, 0, 0.1) 0%,
			rgba(102, 204, 0, 0.2) 90%
		);
	}
	.zb-3 {
		flex: 1;
		background: linear-gradient(
			90deg,
			rgba(255, 204, 0, 0.1) 0%,
			rgba(255, 204, 0, 0.2) 90%
		);
	}
	.zb-4 {
		flex: 1;
		background: linear-gradient(
			90deg,
			rgba(228, 25, 69, 0.1) 0%,
			rgba(228, 25, 69, 0.2) 90%
		);
	}
}
</style>